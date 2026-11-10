# Shared VPC with Resource Access Manager

## The idea

One account (the platform account) **owns** a VPC. It uses AWS Resource Access Manager (RAM) to **share the private subnets** with product accounts. A product account then launches clusters, databases and instances **into those subnets** as if they were its own, but it did not build the network and cannot change it.

```mermaid
sequenceDiagram
    participant Owner as Platform account (owner)
    participant RAM as RAM
    participant Org as Organization
    participant Prod as Product account (participant)
    Owner->>Owner: Create VPC, private subnets, routes, NAT
    Owner->>RAM: Create resource share, add subnets
    Owner->>RAM: Add principal: the products OU
    RAM->>Org: Check sharing is enabled for the organization
    RAM->>Prod: Subnets appear in the product account
    Prod->>Prod: Create cluster or database in the shared subnet
    Note over Owner,Prod: Owner keeps routes, NAT, flow logs, the VPC. Participant keeps its own workloads and security groups.
```

## Who can do what

| | Owner (platform) | Participant (product) |
|---|---|---|
| Create, change, delete the VPC, subnets, route tables, gateways | Yes | No |
| Launch resources in shared subnets | Yes | Yes |
| See and manage its own resources | Yes | Yes |
| Change or delete the other side's workloads | No | No |
| Manage its own security groups | Yes | Yes |

The product team gets autonomy where it matters (workloads) and none where mistakes are expensive (the network).

## Why not the alternatives

| Option | Good | Bad |
|---|---|---|
| **VPC per product account, peered** | Total autonomy | Address planning per team, peering mesh, N networks to secure, N NAT bills |
| **Transit Gateway between many VPCs** | Scales, central routing and inspection | Per-attachment and per-GB cost, more moving parts, still N networks |
| **Shared VPC with RAM (this repo)** | One network to run, cheap east-west traffic inside the VPC, fast onboarding | Shared subnets need IP planning and ownership rules; the owner account is a high-value target |
| **PrivateLink only** | Strong isolation per service | Great for exposing services, not a general network |

At large scale organizations often combine them: shared VPCs per environment for most products, Transit Gateway for cross-environment and on-premises paths.

## Traps (the part tutorials skip)

1. **Subnet tags and discovery.** Tags set by the owner on a subnet are not reliably visible to participants. Tag-based subnet discovery (for example the Kubernetes load balancer controller finding subnets by tag) can therefore fail in a participant account. **Pass subnet ids explicitly** to the controller and verify in your own account.
2. **IP exhaustion is shared.** Every product uses the same subnets. Size them for the whole environment, alert on utilisation and reserve secondary ranges.
3. **Quotas belong to the owner.** Security groups per interface and NAT throughput are VPC-level. One noisy product can use them up.
4. **Cost allocation.** Data transfer and NAT charges land on the platform account. Use flow logs and tags to charge back, or accept it as a platform cost.
5. **Blast radius of the owner.** The platform account can break every product in its environment. Keep human access tiny, require pull requests, and review changes like production code.
6. **Share with an OU, not a list of accounts.** A newly vended account gets access by being placed in the OU. A list drifts.
7. **Deleting a share removes access.** Resources already running in shared subnets keep running, but new launches fail. Treat the share as production.
8. **Ordering.** The organization must have RAM sharing enabled first, or the share to an OU stays pending.

## How it looks in this repo

- Module: [`modules/shared-vpc`](../modules/shared-vpc/main.tf) creates the VPC, subnets, NAT, flow logs, and the RAM share of **private subnets only** (a test asserts the public subnets are not shared).
- Stack: [`live/platform/dev`](../live/platform/dev/main.tf) calls the module with the products OU as the principal.
- Switch on RAM for the organization: [`modules/organization`](../modules/organization/main.tf).
- A product reads the subnet ids from this stack's outputs. In [`infra-live`](https://github.com/guhasourav1990-art/infra-live) those ids are the `vpc_id` and private subnet inputs of the product stack.

## NAT choices

| Mode | Cost | Failure behaviour | Use in |
|---|---|---|---|
| `none` | none | no outbound internet | isolated or air-gapped workloads |
| `single` | one gateway | a zone failure cuts outbound for all | dev, stage |
| `per-az` | one gateway per zone | a zone failure cuts only that zone | prod |

## Questions to ask in a design review

1. How many addresses does the whole environment need in three years, and who tracks it?
2. What happens to every product if the platform account is compromised?
3. Which traffic must leave the VPC, and through which controlled path?
4. Who pays for NAT and cross-zone traffic?
5. How does a product team ask for a change to a shared subnet?

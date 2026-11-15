# aws-landing-zone

A reference **AWS account foundation** written as plain Terraform: an organization, a clear account model, guardrails, a shared network that product accounts use through AWS Resource Access Manager (RAM), and a state backend per environment.

It answers one question: **how do you split a company's products across AWS accounts so that teams move fast, blast radius stays small, and one platform team keeps the shared parts consistent?**

> Everything here is original and generic. The organization "acme", account ids such as `111111111111` and addresses on `example.com` are placeholders. Nothing was applied to a real account. See [Verified status](#verified-status).

## The idea in one picture

```mermaid
flowchart TB
    MGMT["Management account<br/>organization · OUs · SCPs · account vending"]
    subgraph SEC["Security OU"]
      SECACC["Security account<br/>detection · audit access"]
      LOG["Log-archive account<br/>immutable audit and flow logs"]
    end
    subgraph INFRA["Infrastructure OU: one platform account per environment"]
      PD["Platform-dev"]
      PS["Platform-stage"]
      PP["Platform-prod"]
    end
    subgraph WORK["Workloads OU: one account per product per environment"]
      OD["orders-dev"]
      OS["orders-stage"]
      OP["orders-prod"]
    end
    MGMT --> SEC
    MGMT --> INFRA
    MGMT --> WORK
    PD -- "RAM: shared subnets" --> OD
    PS -- "RAM: shared subnets" --> OS
    PP -- "RAM: shared subnets" --> OP
    OD -. "flow and audit logs" .-> LOG
    OS -. "flow and audit logs" .-> LOG
    OP -. "flow and audit logs" .-> LOG
```

**Platform accounts own the shared things** (VPC, state, registry, GitOps hub). **Product accounts own workloads** (clusters, databases, queues). Product teams get subnets through RAM, so they never build or peer networks.

## Read in this order

| # | Page | You learn |
|---|---|---|
| 1 | [Account model](docs/account-model.md) | Which account exists, why, and who owns what |
| 2 | [Shared VPC with RAM](docs/ram-shared-vpc.md) | How a platform account shares subnets, and the traps |
| 3 | [Bootstrap order](docs/bootstrap-order.md) | The chicken-and-egg problem and the order that solves it |
| 4 | [Guardrail catalogue](docs/scp-catalogue.md) | Each service control policy and why it exists |
| 5 | [Decision records](docs/adr/) | The trade-offs (plain Terraform vs Control Tower, one platform account per environment, and more) |

## Layout

```
modules/
  organization/   organization, OUs, RAM sharing switched on
  scp/            one service control policy plus its attachments
  account/        account vending from a YAML list
  ipam/           address plan: one pool per environment, shared by RAM
  shared-vpc/     VPC, subnets, NAT, flow logs, and the RAM share to products
  state-backend/  encrypted, versioned state bucket per environment (no lock table)
live/
  management/     applied once from the management account
  ipam/           address plan, in the prod platform account
  platform/       dev | stage | prod: thin environments, only inputs differ
scripts/check.sh  formatting, validation, behaviour tests, security scan
docs/             account model, RAM guide, bootstrap, guardrails, decisions
```

## What this repository owns, and what it hands on

| Owned here | Handed to |
|---|---|
| Organization, OUs, guardrails, account vending | every other repository (accounts exist because of this one) |
| Shared VPC per environment, shared to product accounts | [`infra-live`](https://github.com/guhasourav1990-art/infra-live) (platform cluster uses the shared subnets) and each product |
| Terraform state bucket per environment (in the platform account) | every pipeline of that environment |
| Address plan (IPAM) | the VPCs |

Not here, on purpose: the platform EKS cluster and the container registry per environment ([`infra-live`](https://github.com/guhasourav1990-art/infra-live)), the hub ArgoCD and add-ons ([`argocd-platform`](https://github.com/guhasourav1990-art/argocd-platform)), modules ([`terraform-modules`](https://github.com/guhasourav1990-art/terraform-modules)), pipelines ([`platform-workflows`](https://github.com/guhasourav1990-art/platform-workflows)), applications ([`gitops-apps`](https://github.com/guhasourav1990-art/gitops-apps)), the pattern a team copies ([`example-product`](https://github.com/guhasourav1990-art/example-product)), and the reasoning ([`platform-architecture`](https://github.com/guhasourav1990-art/platform-architecture)).

## Verified status

| Claim | Evidence | State |
|---|---|---|
| All modules and stacks are valid Terraform | `scripts/check.sh` | ✅ run locally |
| Sharing, NAT modes and input guards behave as designed (mocked cloud) | `terraform test`, 9 tests | ✅ run locally |
| Security scan clean | checkov, 63 checks passed, 0 failed; the exceptions are written with their reason in `modules/state-backend` | ✅ run locally |
| CI workflow green on GitHub | none | 🎯 not yet run |
| Applied to a real AWS organization | none | 🎯 not done, not claimed |
| VPCs allocated from IPAM automatically | none | 🎯 CIDRs are chosen inside IPAM-reserved ranges by hand |
| Transit Gateway, central egress, inspection | none | 🎯 not modelled |

## Known gaps (on purpose, visible)

- **Mocked, not applied.** A plan against a real organization will find things a mock cannot: service quotas, email uniqueness, SCP side effects.
- **IPAM delegated admin** is not created here. Delegating it needs one call in the management account ([bootstrap order](docs/bootstrap-order.md)).
- **Single region home.** A second region needs a second VPC per platform account and a recovery-tier decision ([system design 01](https://github.com/guhasourav1990-art/platform-architecture/blob/main/docs/system-design/01-multi-region-failover.md)).
- **Identity** (SSO permission sets, break-glass role) is described, not coded.
- **State bucket access logging** is off. It needs the central log-archive bucket, which is not created here. The policy scan exception in `modules/state-backend` says so in the code.

## License

MIT

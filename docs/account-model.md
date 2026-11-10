# Account model

## Why many accounts

An AWS account is the strongest isolation boundary you get by default: its own permissions, its own quotas, its own bill. Splitting by **environment** and **product** limits the damage of any mistake, makes cost attribution trivial, and lets a product team have wide permissions inside its own account while the organization keeps hard limits around it.

The price is coordination. Every shared thing (network, registry, state, logging) now crosses an account boundary, and crossing it safely is the platform team's job. That is what the rest of this repo is about.

## The accounts

| Account | Count | Owns | Does not own |
|---|---|---|---|
| **Management** | 1 | Organization, OUs, SCPs, account vending, billing | Any workload. Nothing runs here. |
| **Security** | 1 | Detection tooling (threat detection, posture), read-only audit access to all accounts | Workloads |
| **Log-archive** | 1 | Immutable audit logs and network flow logs. Write-only for others | Anything else |
| **Platform** | 1 per environment | Shared VPC, Terraform state, container registry, GitOps hub, shared services | A product's databases or clusters |
| **Product** | 1 per product per environment | Clusters, databases, queues, buckets, the product's roles | Networks, state buckets, registries |

```mermaid
flowchart TB
    ROOT["Organization root<br/>baseline SCPs: no leaving org, approved regions, audit protected"]
    ROOT --> SEC["Security OU"]
    ROOT --> INF["Infrastructure OU"]
    ROOT --> WRK["Workloads OU<br/>SCP: no own networks"]
    ROOT --> SBX["Sandbox OU<br/>budget-capped experiments"]
    SEC --> S1["security"]
    SEC --> S2["log-archive"]
    INF --> I1["Platform-Dev OU"]
    INF --> I2["Platform-Stage OU"]
    INF --> I3["Platform-Prod OU"]
    WRK --> W1["Products-Dev OU"]
    WRK --> W2["Products-Stage OU"]
    WRK --> W3["Products-Prod OU"]
    I1 --> PD["platform-dev"]
    I2 --> PS["platform-stage"]
    I3 --> PP["platform-prod"]
    W1 --> OD["orders-dev"]
    W2 --> OS["orders-stage"]
    W3 --> OP["orders-prod"]
```

## What each platform account provides to its products

```mermaid
flowchart LR
    subgraph PLAT["platform-dev account"]
      VPC["Shared VPC<br/>private subnets in three zones"]
      STATE["State bucket<br/>encrypted, versioned"]
      REG["Container registry"]
      HUB["GitOps hub"]
    end
    subgraph PROD["orders-dev account"]
      EKS["Cluster, nodes, pods"]
      DB["Database"]
      Q["Queue and buckets"]
    end
    VPC -- "RAM: subnets" --> EKS
    VPC -- "RAM: subnets" --> DB
    EKS -- "pulls images" --> REG
    HUB -- "deploys to" --> EKS
    PROD -- "pipeline writes its own state prefix" --> STATE
```

Each environment has its **own** platform account. A dev mistake in the shared network cannot touch prod, and prod's platform account can have tighter access and change control.

## Rules of thumb

1. **Humans do not use the management account** for anything except organization changes.
2. **Product accounts are cattle.** Created by a pull request to `accounts.yaml`, from the same baseline, removable.
3. **Environments never share an account.** Not even a "small" one.
4. **Shared resources have one owner.** The platform account owns the VPC; products consume it.
5. **Logs leave the account they are written in.** An attacker who owns a product account must not be able to erase its history.

## Naming and tags (placeholders)

| Thing | Pattern | Example |
|---|---|---|
| Account | `<product>-<env>` or `platform-<env>` | `orders-prod` |
| Email | `aws+<account>@<company-domain>` | `aws+orders-prod@example.com` |
| State bucket | `<org>-<env>-tfstate-<account-id>` | `acme-prod-tfstate-333333333333` |
| Tags (required) | `environment`, `owner`, `purpose`, `managed-by` | set by the account module and provider defaults |

## What to read next

- [Shared VPC with RAM](ram-shared-vpc.md)
- [Decision 0002: a platform account per environment](adr/0002-platform-account-per-environment.md)

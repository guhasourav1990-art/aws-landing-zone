# ADR-0002: One platform account per environment owns shared network, state and registry

- **Status:** Accepted
- **Deciders:** platform owner
- **Last reviewed:** 2026-11-10

## Context
Many products each need dev, stage and prod. Shared concerns (network, Terraform state, container registry, GitOps hub) must live somewhere. Putting them in every product account multiplies work; putting them in one account for all environments destroys isolation.

## Options
1. Everything inside each product account.
2. One shared-services account for all environments.
3. One platform account per environment, plus product accounts per environment.

## Decision
Option 3. `platform-dev`, `platform-stage` and `platform-prod` each own the shared VPC (shared to product accounts through RAM), the state bucket, the registry and the GitOps hub for their environment only.

## Consequences
- ✅ A change or compromise in dev's platform cannot reach prod.
- ✅ Prod's platform account can have tighter access and change control than dev's.
- ✅ Product teams focus on workloads, not networking.
- ⚠️ Three platform accounts to run instead of one; standardize them through the same modules (they differ only by inputs).
- ⚠️ Each platform account is a high-value target and a shared dependency. Minimise human access, monitor it, plan quotas and IP space.
- 🔁 Revisit if a product needs network autonomy, or if the environment count grows so far that a regional split is better than a per-environment one.

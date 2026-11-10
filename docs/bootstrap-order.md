# Bootstrap order

Terraform needs somewhere to keep its state, but the place to keep state is created by Terraform. The same circle exists for accounts: you need an organization to create accounts, and accounts to run the pipelines that manage the organization. This page is the order that breaks the circle.

```mermaid
flowchart TB
    A["1. Create the management account by hand<br/>MFA on root, no workloads, billing contact"] --> B["2. Local state for the management stack<br/>terraform apply from a laptop, once"]
    B --> C["3. Apply live/management<br/>organization, OUs, SCPs, vend accounts"]
    C --> D["4. Create the state bucket for management<br/>move management state into it"]
    D --> E["5. Delegate IPAM and security services<br/>one call each from the management account"]
    E --> F["6. In each platform account: create the pipeline role<br/>trusted by the CI provider via OIDC"]
    F --> G["7. Apply live/platform/dev, stage, prod<br/>VPC, RAM share, state bucket"]
    G --> H["8. From here, everything is a pull request and a pipeline"]
```

| Step | Who | Notes |
|---|---|---|
| 1 | A human | The only manual account. Use a shared mailbox, MFA on the root user, and write down who holds it. |
| 2 to 4 | A human, once | `backend "s3"` is commented out in `live/management/main.tf`. Apply with local state, create the bucket, enable the backend, run `terraform init -migrate-state`. |
| 5 | A human | Delegated administrator for IPAM and for security services, so those run in member accounts, not in management. |
| 6 | A human, once per platform account | One role per platform account, trusted by the CI provider's OIDC identity and scoped to this repository and branch. No static keys. |
| 7 | The pipeline | First automated apply. Review the plan like production code. |
| 8 | Everyone | Account vending, network and guardrail changes are now pull requests. |

## Rules for the manual steps

- **Write down every manual step.** If it is not in this page, it will be forgotten.
- **Time-box them.** Manual access is for bootstrapping, not operating.
- **After step 8, remove standing human admin access** to the management account except through a tested break-glass path.

## What can go wrong

| Risk | Detection | Mitigation |
|---|---|---|
| State lost before the bucket exists | Plan wants to recreate the organization | Back up local state at step 2; the organization resource is imported, not recreated |
| SCP locks out operators | Access errors right after apply | Attach new SCPs to a test OU first; keep a break-glass role exempt |
| Account email already used elsewhere | Vending fails | One mailbox pattern with plus-addressing; check uniqueness before a plan |
| Pipeline role over-trusted | Review of the trust policy | Trust only this repository and branch |

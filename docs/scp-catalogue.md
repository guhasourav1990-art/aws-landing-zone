# Guardrail catalogue (service control policies)

A **service control policy (SCP)** is a ceiling: it limits what accounts in an OU can ever do, even for their administrators. It never grants access by itself. SCPs do **not** apply to the management account, which is one more reason to run nothing there.

**Design rules:** few policies, each one simple enough to explain in a sentence, each with a stated reason and a way around it. Roll out to a test OU first.

| Policy | Attached to | What it stops | Why | Way around |
|---|---|---|---|---|
| `deny-leave-organization` | Root | An account removing itself from the organization | Leaving removes every guardrail | None; ask the platform team |
| `deny-root-user` | Infrastructure and Workloads OUs | The root user of member accounts acting | Root has no MFA-per-person trail and cannot be limited by IAM | Humans use SSO roles; account recovery goes through the management account |
| `region-restriction` | Root | Any action outside approved regions (global services exempt) | Smaller attack surface, simpler cost and compliance story | Add a region to the list by pull request |
| `protect-audit-and-detection` | Root | Stopping or deleting audit trails, config recording and threat detection | An attacker's first move is to blind you | A named break-glass role in the security account |
| `keep-s3-public-access-block` | Root | Removing the account-level S3 public access block | One typo should not publish a bucket | None; use a specific, reviewed exception |
| `workloads-use-shared-network` | Workloads OU | Product accounts creating VPCs, gateways or peering | Forces use of the shared network ([RAM guide](ram-shared-vpc.md)) | Sandbox OU for experiments |

## Testing a guardrail

1. Create a throwaway account in the Sandbox OU.
2. Attach the new policy to the Sandbox OU only.
3. Try the denied action (it must fail) and a normal action (it must succeed).
4. Move the attachment to the real OU in a separate pull request.

## Anti-patterns

- **Allow-list SCPs at the root** (deny everything except a list). Fragile: every new service breaks someone.
- **Dozens of tiny policies.** Nobody can say what an account may do.
- **No break-glass.** The first real incident becomes a lockout.
- **Using SCPs as permissions.** They only limit; accounts still need IAM policies.

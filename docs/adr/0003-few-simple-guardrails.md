# ADR-0003: Few, simple guardrails, rolled out through a test OU

- **Status:** Accepted
- **Deciders:** platform owner
- **Last reviewed:** 2026-11-10

## Context
Service control policies are powerful and easy to get wrong. A bad one can lock out every operator. Too many make the real permissions of an account impossible to explain.

## Options
1. **No SCPs;** rely on IAM and review.
2. **Many fine-grained SCPs,** one per risk.
3. **A short list of deny policies,** each explainable in one sentence, tested in a Sandbox OU before use.

## Decision
Option 3. Six policies at the start ([catalogue](../scp-catalogue.md)). Deny-lists, never allow-lists at the root. Every policy has a named way around it, and a break-glass role exempt from the audit-protection policy.

## Consequences
- ✅ Hard limits an administrator cannot remove: audit stays on, accounts stay in the organization, regions stay approved.
- ✅ Anyone can read the full list in a minute.
- ⚠️ SCPs do not apply to the management account, so it must stay empty of workloads.
- ⚠️ Some risks (misconfigured security groups, over-broad IAM) need other controls: policy as code in pipelines, posture scanning.
- 🔁 Add a policy only after a real incident or review shows the need, and test it in the Sandbox OU first.

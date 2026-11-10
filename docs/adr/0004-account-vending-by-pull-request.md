# ADR-0004: Accounts are vended by editing a YAML list in a pull request

- **Status:** Accepted
- **Deciders:** platform owner
- **Last reviewed:** 2026-11-10

## Context
Account creation that takes weeks (tickets, hand-built accounts) is a main reason product teams work around the platform. Fully automated self-service with no review is a different risk: account sprawl and unowned cost.

## Options
1. **Ticket, then manual console work.** Slow, inconsistent.
2. **Pull request to a YAML list; the pipeline vends the account.** Reviewed, auditable, fast.
3. **Self-service portal that calls APIs directly.** Fastest, needs more building and its own guardrails.

## Decision
Option 2. A new account is one entry in `live/management/accounts.yaml` with an email, an OU, an environment, a purpose and an owner. Review checks the owner and the OU. The pipeline applies it. A portal (option 3) can later write the same file.

## Consequences
- ✅ Every account has an owner and a purpose from day one, recorded in Git.
- ✅ Accounts are created from the same baseline every time.
- ⚠️ Still a human review step. Acceptable until volume justifies a portal.
- ⚠️ Closing an account is manual on purpose; the module never closes accounts on delete.
- 🔁 Revisit with a portal once more than a few accounts a week are requested.

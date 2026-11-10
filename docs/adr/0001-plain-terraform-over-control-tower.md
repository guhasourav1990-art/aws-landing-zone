# ADR-0001: Plain Terraform on AWS Organizations, with Control Tower as the documented alternative

- **Status:** Accepted
- **Deciders:** platform owner
- **Last reviewed:** 2026-11-10

## Context
A landing zone can be built three ways. This repository is meant to be read and learned from, and the accounts must be managed through pull requests like every other piece of infrastructure.

## Options
1. **AWS Control Tower with Account Factory for Terraform (AFT).** AWS runs the baseline: guardrails, log archive, account factory. Fastest to a compliant start.
2. **Plain Terraform on AWS Organizations.** You write the organization, OUs, SCPs and vending yourself.
3. **Community landing-zone framework.** A large third-party module set.

## Decision
Option 2. Every control is visible in code and every behaviour can be explained line by line.

## When to choose Control Tower instead
- A small platform team that needs a compliant baseline in weeks, not months.
- A compliance regime that expects managed, AWS-attested guardrails.
- Many accounts created by people who are not Terraform users (the console account factory helps).

## Consequences
- ✅ Nothing hidden; the code is the documentation. Easy to teach and to test.
- ✅ No dependency on a managed layer's upgrade schedule.
- ⚠️ You own everything: baseline logging, drift, and upgrades are your work.
- ⚠️ Fewer built-in detective guardrails than Control Tower ships.
- 🔁 Revisit when the account count or compliance demand makes owning the baseline the wrong use of the team's time. Control Tower and plain SCPs can coexist, so the move is gradual.

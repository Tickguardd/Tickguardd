# ADR-0009: Infra stack merges via GitHub stacked PRs

- **Status:** Accepted
- **Date:** 2026-12

## Context
Infra work was delivered as a chain of dependent PRs. After a develop → main release, GitHub treated the remaining PRs as one stack based on `main` and disallowed retargeting.

## Decision
Merge the stack into `main` (merge commits, not squash) using 'Merge stack', then resync `develop` from `main`. Stale-approval dismissal stays on, so a stack rebase means re-approval.

## Consequences
- Keeps the review history intact.
- This batch skipped `develop`, recorded here deliberately.
- Future infra changes go as single PRs into develop.

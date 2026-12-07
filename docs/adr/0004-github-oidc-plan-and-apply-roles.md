# ADR-0004: GitHub OIDC with separate plan and apply roles

- **Status:** Accepted
- **Date:** 2026-12

## Context
CI needs AWS access. Long-lived access keys in GitHub secrets are a common breach path.

## Decision
No static keys. GitHub Actions assumes IAM roles via OIDC:
- `tickguard-ci-plan`: ReadOnlyAccess + state access; trusted for PRs, main and develop.
- `tickguard-ci-apply`: trusted **only** for the `aws-dev` GitHub environment (exact match), which requires a second person's approval.
Trust policies use GitHub's **immutable subject** (`repo:owner@id/repo@id`).

## Consequences
- Proven read-only: the plan role gets AccessDenied creating a bucket (evidence 04).
- Repo-name takeover can't assume the roles (IDs change on re-creation).
- The apply role is broad (AdministratorAccess) for now; scoping it down is follow-up work.

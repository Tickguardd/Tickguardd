# Evidence 04: AWS guardrails, keyless CI and public-repo controls

Dates: 2026-11-26 (bootstrap, OIDC) and 2026-11-28 (pre-public checks, go-public). Decision record: issue #125. PR: #124.

## Bootstrap (applied from a laptop, then state migrated to S3)
- State bucket `tickguard-tfstate-<account>`: KMS customer-managed key (rotation on), versioned, public access blocked; S3-native locking (`use_lockfile`)
- Reused the existing GitHub OIDC provider (audience `sts.amazonaws.com`)
- `tickguard-ci-plan`: ReadOnlyAccess plus scoped state/KMS access; trusted for PRs, `main` and `develop`
- `tickguard-ci-apply`: trusted only for the `aws-dev` GitHub environment (exact `StringEquals` match)
- `tickguard-monthly` budget: $40, alerts at 50/80/100% actual and 100% forecast
- 12 resources created; re-plan clean after the state migration

## Keyless CI proof (`aws-oidc-check` workflow)
- GitHub Actions assumes `tickguard-ci-plan` through OIDC, with no stored AWS keys
- Reads the Terraform state bucket
- Trying to create a bucket returns `AccessDenied`, so the plan role really is read-only
- The job only runs for same-repo PRs (fork guard)

## Issue found and fixed
- First run failed with `Not authorized to perform sts:AssumeRoleWithWebIdentity`
- Cause: the repo uses GitHub's **immutable OIDC subject** (`repo:Tickguardd@<owner-id>/Tickguardd@<repo-id>:...`), not `repo:owner/name`
- Fix: trust policies now match the ID-based subject. This also protects against repo-name takeover, because a re-created repo gets new IDs

## Pre-public security checks (requested by the reviewer in #125)
1. Trust policies verified: plan role limited to this repo's PRs/main/develop; apply role limited to `environment:aws-dev`
2. Fork safety: no `pull_request_target`; same-repo guard on the AWS job; GitHub doesn't issue OIDC tokens to fork PRs
3. Secrets: Trivy filesystem scan and gitleaks full-history scan (all branches and all PR refs): no leaks

## Controls applied right after going public
- `aws-dev` environment: required reviewers demab14 and edebo98, **no self-approval**, deployments from `main` only
- Branch protection on `main` and `develop`: PR plus 1 approval, admins included, stale approvals dismissed, conversations must be resolved, no force-push or delete
- Default `GITHUB_TOKEN` read-only; Actions can't approve PRs
- Workflows from outside contributors need approval before they run

## Follow-up
- Required status checks (`terraform-local`, `aws-oidc-check`) to be added once the infra PR stack is merged into `develop`, and once the workflows skip cleanly on non-infra PRs

# Evidence 10: Backend image pipeline + scoped ECR push role (2026-12-09)

**Date:** 2026-12-07 → 2026-12-09  **PR:** #157  **Status:** reviewed locally, waiting on #150 / #155 before CI goes green

## Goal
Every backend change is tested, built, scanned and (on `main`) pushed to ECR with no long-lived AWS keys, and the CI identity that pushes images cannot do anything else in the account.

## What was built
| Piece | Detail |
|---|---|
| `tickguard-ci-ecr-push` IAM role (bootstrap) | OIDC trust: `sub` must **equal** `…:ref:refs/heads/main`. PRs, forks, other branches and environment-scoped jobs cannot assume it |
| Role permissions | `ecr:GetAuthorizationToken` (needs `*`) + push/read actions on `arn:aws:ecr:eu-west-2:<acct>:repository/tickguard/*` only |
| `app-image.yml` workflow | PR: pytest → buildx → Trivy (SARIF to Security tab) → gate on fixable CRITICAL. `main`: same, then push `tickguard/backend:main-<UTC ts>-<sha>` |
| Tag scheme | immutable in ECR, sortable for Flux `ImagePolicy` (#138) |

**Why a third role:** `ci-plan` is read-only and `ci-apply` is approval-gated with AdministratorAccess. Image pushes need neither the gate nor the blast radius.

## Verification
| Check | Result |
|---|---|
| `terraform fmt` / `validate` (bootstrap) | ok / valid |
| `tflint` (github-oidc module) | clean |
| `trivy config` (github-oidc module) | 0 misconfigurations |
| `terraform plan` (bootstrap, admin) | **2 to add, 0 to change, 0 to destroy**: role + inline policy only; state bucket, KMS key and existing roles untouched |
| Trivy on the #154 backend image (local baseline) | **0 CRITICAL**; HIGH: `setuptools 70.3.0` (CVE-2025-47273, fixed 78.1.1) and `openssl` QUIC DoS (fixed 3.5.10). Fixes suggested in the #154 review |
| #154 image runtime | non-root `appuser`, 187 MB, `HEALTHCHECK`; startup fails without DB env (import-time engine). Raised in review |

## Screenshots
- `screenshots/40-trivy-backend-baseline.png`: Trivy baseline on the #154 image
- `screenshots/41-bootstrap-ecr-push-plan.png`: bootstrap plan, 2/0/0
- `screenshots/41b-plan-posted-on-pr.png`: plan posted to #157 for review
- `screenshots/38-stack-merged.png`: infra stack #122→#127 merged to `main` (prerequisite)
- `screenshots/39-apply-waiting-approval.png`: first aws-dev apply held at the `aws-dev` environment gate
- `screenshots/34-nightly-cost-check.png`, `34b-nightly-cost-summary.png`: nightly leftovers check, 0 items, $0.25 month-to-date

## Rollout (remaining)
1. Merge #150, then the branch sync #155/#156 (puts `nightly-leftovers` on the default branch so its schedule runs)
2. Merge #157 → `terraform apply` in `bootstrap/` → `gh variable set AWS_ECR_PUSH_ROLE_ARN`
3. First aws-dev apply (run #5) creates the ECR repos
4. First image push when #154 lands on `main`

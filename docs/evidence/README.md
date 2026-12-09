# TickGuard: Build Evidence

A dated record of each milestone, with real command output and screenshots.

| # | Date | Milestone | Evidence |
|---|------|-----------|----------|
| 01 | 2026-11-26 | Local environment: Kind (general + latency-critical pools), Floci 2.5.0, Makefile | [01-local-environment](./2026-11-26-01-local-environment.md) |
| 02 | 2026-11-26 | Terraform s3-state + ecr modules applied to Floci (8 resources, re-plan clean) | [02-terraform-on-floci](./2026-11-26-02-terraform-on-floci.md) |
| 03 | 2026-11-26 | CI pipeline green: fmt/tflint/trivy/plan/apply on Floci; fixed AWS-0132, tflint warnings, Node 20 deprecation | [03-ci-pipeline](./2026-11-26-03-ci-pipeline.md) |
| 04 | 2026-11-28 | AWS guardrails: KMS state, OIDC plan/apply roles, budget; keyless CI proven; immutable-subject fix; repo public with environment approvals and branch protection | [04-aws-guardrails](./2026-11-28-04-aws-guardrails.md) |
| 05 | 2026-12-03 | aws-dev VPC + EKS (general spot + latency-critical pools) + ECR planned in CI (74 resources); documented Trivy exceptions; approval-gated plan/apply/destroy pipeline | [05-aws-dev-eks-pipeline](./2026-12-03-05-aws-dev-eks-pipeline.md) |

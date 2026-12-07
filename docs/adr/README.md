# Architecture Decision Records

| ADR | Decision |
|---|---|
| [0001](./0001-local-aws-emulation-with-floci.md) | Test Terraform against Floci before real AWS |
| [0002](./0002-latency-critical-node-pool.md) | Separate, tainted latency-critical node pool |
| [0003](./0003-single-nat-gateway-in-dev.md) | One NAT gateway in aws-dev |
| [0004](./0004-github-oidc-plan-and-apply-roles.md) | GitHub OIDC with separate plan and apply roles |
| [0005](./0005-remote-state-s3-native-locking-kms.md) | Remote state in S3 with native locking and KMS |
| [0006](./0006-flux-gitops-pull-over-https.md) | Flux GitOps, pulling the public repo over HTTPS |
| [0007](./0007-accepted-trivy-exceptions.md) | Documented Trivy exceptions with expiry |
| [0008](./0008-public-repo-with-environment-approvals.md) | Public repo with approval-gated deployments |
| [0009](./0009-stacked-prs-merge-to-main.md) | Infra stack merges via GitHub stacked PRs |
| [0010](./0010-alerting-and-runbooks.md) | Alerts as code on tail latency, with runbooks |

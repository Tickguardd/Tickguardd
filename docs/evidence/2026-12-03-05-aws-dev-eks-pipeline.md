# Evidence 05: aws-dev VPC + EKS + ECR, and the approval-gated pipeline

Dates: 2026-11-28 (Terraform for VPC/EKS/ECR) and 2026-12-03 (plan/apply/destroy pipeline). PRs: #126, #127.
Status: **planned and reviewed in CI, not yet applied.** The first apply happens through the pipeline after both reviewers approve.

## What the plan builds (74 resources)
- **VPC** `10.20.0.0/16` across 3 AZs: /20 private subnets for nodes and pods, /24 public subnets for load balancers (tagged for the AWS Load Balancer Controller)
- **One NAT gateway** (a dev cost choice; prod would use one per AZ), plus a free **S3 gateway endpoint** so ECR image layers skip the NAT
- **EKS** (terraform-aws-modules/eks v21), Kubernetes 1.37:
  - `general` node group: spot `t3.medium`/`t3a.medium`, 1–3 nodes
  - `latency-critical` node group: on-demand `c6i.large`, labelled and tainted `tickguard.io/pool=latency-critical:NoSchedule` (the same scheduling model as the local Kind cluster)
  - API endpoint: private, plus public **restricted to admin IPs**
  - Admins granted explicitly through **EKS access entries** (an IAM user and the CI apply role), not "whoever created the cluster"
  - Control-plane logs (api, audit, authenticator), 7-day retention
  - Add-ons: CoreDNS, kube-proxy, VPC CNI, Pod Identity agent
- **ECR**: `tickguard/frontend` and `tickguard/backend` (immutable tags, scan on push)
- State in `s3://tickguard-tfstate-<account>/aws-dev/terraform.tfstate` (KMS, S3-native locking)
- Estimated running cost: about **$0.28/hour** while up; torn down after each session

## Security findings: documented, not silenced
Trivy raised two CRITICAL findings, both from the EKS module's defaults. Each is accepted **for aws-dev only**, with its mitigation and an **expiry date** in `infrastructure/terraform/.trivyignore`:

| Finding | Mitigation in aws-dev | Prod approach |
|---|---|---|
| AWS-0040: public EKS endpoint | Public access limited to admin /32s; private endpoint on; IAM auth required | Private-only endpoint, reached via VPN/SSM |
| AWS-0104: node egress 0.0.0.0/0 | Needed for ECR/STS/EKS APIs and registries via NAT | VPC interface endpoints and an egress allow-list |

## Pipeline: `terraform-aws-dev` (+ `terraform-aws-dev-destroy`)
| Trigger | Role | Gate | Result |
|---|---|---|---|
| Pull request | `tickguard-ci-plan` (read-only, OIDC) | Same-repo PRs only | Plan posted as a PR comment |
| Merge to `main` / manual run on `main` | `tickguard-ci-apply` (OIDC) | **`aws-dev` environment approval**; no self-review; admin bypass off | `terraform apply` |
| Manual destroy | `tickguard-ci-apply` | Typed `destroy` confirmation **and** approval | Destroy, then a check that no `Env=aws-dev` resources remain |

- One concurrency group, so two runs can never touch the state at the same time
- Inputs come from repo **variables** (Kubernetes version, admin ARNs) and a **secret** (admin CIDRs)
- `admin_cidrs` is marked `sensitive`, so the admin IP never appears in public plan output

## Proof (PR #127)
- `terraform-aws-dev / plan (read-only role)`: **success** in 28s
- Bot comment: **"Plan: 74 to add, 0 to change, 0 to destroy."**
- The admin IP appears **0 times** in the public comment; the endpoint CIDRs show as `(sensitive value)`
- `apply` job correctly **skipped** on a PR

## Screenshots
- `screenshots/20-ci-plan-comment.png`: plan comment on PR #127

## Next
Partner review and merge of #121 → #122 → #124 → #126 → #127 into `develop`, then `develop` → `main`. The first EKS apply happens through the approval gate, followed by an approval-gated destroy.

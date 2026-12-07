# TickGuard

A cloud-native, **simulated** low-latency trading platform, built to show how a production platform team runs one: infrastructure as code, keyless CI/CD, GitOps, observability, and failure testing.

> TickGuard is a portfolio project. It uses simulated trading data and fictional balances, and does not process real financial transactions.

## Architecture

```mermaid
flowchart LR
  dev([Engineer]) -->|pull request| gh[GitHub<br/>Tickguardd/Tickguardd]

  subgraph CI["GitHub Actions (OIDC, no stored keys)"]
    tl[terraform-local<br/>fmt · tflint · Trivy · plan/apply on Floci]
    plan[terraform-aws-dev plan<br/>read-only role]
    apply[terraform-aws-dev apply<br/>apply role, needs approval]
    nightly[nightly-leftovers<br/>cost safety net]
  end

  gh --> tl
  gh --> plan
  gh -->|merge to main| apply

  subgraph AWS["AWS eu-west-2 (aws-dev)"]
    state[(S3 state<br/>KMS + lockfile)]
    vpc[VPC · 3 AZs · 1 NAT]
    eks[EKS]
    ecr[(ECR)]
    eks --- gen[general pool<br/>spot]
    eks --- lat[latency-critical pool<br/>on-demand · tainted]
  end

  apply --> vpc --> eks
  apply --> ecr
  plan -.-> state
  apply --> state

  subgraph Cluster["Kubernetes (Kind locally / EKS)"]
    flux[Flux] --> infra[infrastructure<br/>metrics-server · Prometheus · Grafana · Alertmanager]
    flux --> apps[apps<br/>hot-path service · alerts · dashboards]
  end

  gh -->|Flux pulls over HTTPS| flux
```

## What's built

| # | Milestone | Evidence |
|---|---|---|
| 01 | Local environment: Kind (general + latency-critical pools) and Floci | [01](docs/evidence/2026-11-26-01-local-environment.md) |
| 02 | Terraform modules (S3 state, ECR) applied to Floci | [02](docs/evidence/2026-11-26-02-terraform-on-floci.md) |
| 03 | CI pipeline: fmt, tflint, Trivy, plan/apply on Floci, idempotency check | [03](docs/evidence/2026-11-26-03-ci-pipeline.md) |
| 04 | AWS guardrails: KMS state bucket, OIDC plan/apply roles, budget, public-repo controls | [04](docs/evidence/2026-11-28-04-aws-guardrails.md) |
| 05 | aws-dev VPC + EKS + ECR, approval-gated plan/apply/destroy pipeline | [05](docs/evidence/2026-12-03-05-aws-dev-eks-pipeline.md) |
| 06 | Flux GitOps: a git push changes the cluster, no kubectl | [06](docs/evidence/2026-12-03-06-flux-gitops-kind.md) |
| 07 | Prometheus + Grafana via GitOps, dashboard as code, load test | [07](docs/evidence/2026-12-05-07-monitoring-gitops.md) |
| 08 | Alerts as code + runbooks, chaos-tested | [08](docs/evidence/2026-12-07-08-alerts-as-code.md) |
| 09 | Autoscaling (HPA) and disruption protection (PDB) | [09](docs/evidence/2026-12-07-09-pdb-hpa.md) |

Design decisions: [docs/adr](docs/adr/README.md) · Runbooks: [docs/runbooks](docs/runbooks/README.md)

## Repository layout

```
frontend/                 React + Vite trading UI
backend/                  FastAPI service (/health, /ready)
infrastructure/
  local/                  Kind cluster + Floci (local AWS)
  terraform/
    bootstrap/            state bucket, OIDC roles, budget (applied once)
    modules/              s3-state, ecr, github-oidc, vpc, eks
    environments/         local (Floci), aws-dev (real AWS)
kubernetes/
  clusters/kind/          Flux entry point: infrastructure → apps
  infrastructure/         namespaces, metrics-server, kube-prometheus-stack (+ overlays)
  apps/                   hot-path service, alerts, dashboards
docs/                     evidence, ADRs, runbooks
.github/workflows/        CI: terraform-local, aws-oidc-check, terraform-aws-dev, nightly-leftovers
```

## Run it locally

Prerequisites are checked by `make doctor` (Docker, kubectl, kind, helm, terraform, flux, aws, tflint, trivy).

```bash
make doctor
make up                          # Kind cluster (2 pools) + Floci
make flux-up BRANCH=develop      # Flux installs monitoring, then apps, from Git
make flux-status
make local-plan && make local-apply   # Terraform against Floci
make down
```

Grafana: `kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3000:80`, then open the **TickGuard - Overview** dashboard.

## Deploy to AWS (aws-dev)

1. Open a PR touching `infrastructure/terraform/`. CI posts the **plan** as a PR comment (read-only role).
2. Merge to `main`. The **apply** job waits for approval in the `aws-dev` environment (a different maintainer must approve).
3. When finished, run **terraform-aws-dev-destroy** (typed confirmation + approval). The nightly check flags anything left running.

## Security controls

- No long-lived AWS keys: GitHub OIDC with immutable-subject trust policies
- Four-eyes approval on every AWS apply; branch protection on `main` and `develop`
- Trivy on every Terraform PR; exceptions documented with expiry
- KMS-encrypted, versioned, locked Terraform state
- Admin IP marked `sensitive`, so it never appears in public plan output

## Roadmap

From the original project goals:

- **Configuration management with Ansible**: environment-specific inventories, no secrets in Git
- **Application delivery**: Dockerfiles, image build + Trivy scan + push to ECR via OIDC, Helm charts, Flux image automation
- **Performance engineering**: Guaranteed QoS and CPU pinning on the latency pool, latency benchmarks (k6), SLO-based histogram buckets
- **Chaos engineering and incident recovery**: node loss on the latency pool, recovery timelines, incident reports
- **EKS go-live**: first approval-gated apply, Flux and monitoring on EKS, secrets from a secret store

## Team

- **@demab14**: infrastructure, CI/CD, GitOps, observability
- **@edebo98**: application (frontend, backend), project management

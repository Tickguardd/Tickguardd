# Evidence 06: Flux GitOps on the local Kind cluster (2026-12-03)

PR: #128 (`feature/gitops-flux-kind` → `develop`).

## Design
- The repo is public, so Flux **pulls over HTTPS with no credentials**. There are no deploy keys or tokens, Flux never pushes, and branch protection on `main`/`develop` stays intact.
- Two objects are created imperatively (`make flux-up BRANCH=…`): the `GitRepository` source (polled every 1 minute) and the `cluster` Kustomization. **Everything else is declared in Git.**
- Layout:
  ```
  kubernetes/
  ├── clusters/kind/            # entry point: infrastructure → apps (dependsOn)
  ├── infrastructure/base/      # namespaces (tickguard, monitoring), HelmRepositories, metrics-server
  ├── infrastructure/kind/      # Kind overlay: metrics-server --kubelet-insecure-tls (Kustomize JSON patch)
  ├── apps/base/podinfo/        # HelmRelease pinned to the latency-critical pool
  └── apps/kind/
  ```
- podinfo stands in for a "hot path" service: `nodeSelector: tickguard.io/pool=latency-critical` **plus** a toleration for the pool's `NoSchedule` taint, so it can run **only** on that pool, and nothing else can.

## Result on Kind
| Check | Result |
|---|---|
| Kustomizations `cluster`, `infrastructure`, `apps` | All Ready; `apps` waited for `infrastructure` (dependsOn) |
| HelmReleases | `metrics-server` 3.14.0 and `podinfo` 6.17.0 installed by Flux |
| Placement | podinfo Running on `tickguard-worker2` (latency-critical) |
| Metrics | `kubectl top nodes` working (metrics-server via GitOps); worker2 near-idle because the taint keeps general workloads off |

## GitOps proof: change Git, the cluster follows
1. Edited **only** `apps/base/podinfo/helmrelease.yaml`: replicas 1 → 2, plus a custom UI message. Committed and pushed.
2. Flux detected the new commit with no manual trigger: `new upstream revision 'feature/gitops-flux-kind@sha1:609495b9'`, then `stored artifact`.
3. The HelmRelease upgraded itself: a new ReplicaSet (`584f746c67` → `7b677879f9`), and **two pods Running on `tickguard-worker2`**.
4. Live check via port-forward: `"message": "TickGuard - deployed by Flux from Git"`.

No `kubectl apply` was used at any point.

## Issues found and fixed
- **Push blocked by GitHub's 100 MB limit.** The branch was cut from `develop`, which doesn't yet have the Terraform `.gitignore` rules, so `git add -A` picked up `.terraform/` provider binaries (775 MB), local state and `terraform.tfvars` (admin IP, email). GitHub rejected the whole push, so **nothing left the laptop**. Fix: undid the commit and added Terraform artifacts to `.git/info/exclude` (local, works on every branch, no conflict with the infra PRs' `.gitignore`).
- **Kind cluster failed to boot** ("could not find a log line … Multi-User System"). Cause: WSL inotify limits. Fix: `fs.inotify.max_user_watches=524288`, `max_user_instances=512`, persisted in `/etc/sysctl.d/99-kind.conf`.
- **Flux CLI out of date** (2.8.6 vs 2.10.1): updated before installing the controllers.

## Screenshots
- `screenshots/21-flux-ready.png`: `make flux-status`, all Ready
- `screenshots/22-podinfo-latency-node.png`: podinfo on `tickguard-worker2`
- `screenshots/23a-flux-detects-commit.png`: Flux picking up the new commit
- `screenshots/23b-gitops-two-pods.png`: two pods after the push

## Next
- After #128 merges: `make flux-up BRANCH=develop` (track `develop` instead of the feature branch)
- Same layout on EKS once aws-dev is applied: a `clusters/eks` entry point and an `infrastructure/eks` overlay

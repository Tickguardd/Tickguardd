# Evidence 07: Prometheus + Grafana through GitOps, with a dashboard as code (2026-12-05)

Branch: `feature/gitops-monitoring` (based on `develop`, which now has Flux).

## What was added (all reconciled by Flux from Git)
| Piece | Detail |
|---|---|
| `kube-prometheus-stack` HelmRelease | chart 94.5.0 (pinned to the current major, `94.x`); Prometheus, Alertmanager, Grafana, node-exporter, kube-state-metrics in `monitoring`; 2-day retention, laptop-sized requests; CRDs managed with `CreateReplace` |
| Selector settings | `serviceMonitorSelectorNilUsesHelmValues: false` (and the same for pods and rules), so Prometheus picks up monitors from **any** namespace, not just its own release |
| Kind overlay | etcd, scheduler, controller-manager and kube-proxy scraping disabled (not reachable on Kind, so they'd only show as false "down" targets) |
| podinfo `ServiceMonitor` | Enabled in the HelmRelease values; scraped every 15s |
| **Dashboard as code** | `apps/base/dashboards/tickguard-overview.yaml`: a ConfigMap labelled `grafana_dashboard: "1"`, loaded automatically by Grafana's sidecar. Panels: request rate, **p50/p99 latency**, CPU busy by node, TickGuard pods running |
| Ordering | `apps` depends on `infrastructure`, so the ServiceMonitor is only applied once the Prometheus CRDs exist; infrastructure timeout raised to 15m for the large chart |

## Results
- All three HelmReleases installed by Flux: `metrics-server` 3.14.0, `kube-prometheus-stack` 94.5.0, `podinfo` 6.17.0
- 8 monitoring pods Running; node-exporter on all 3 nodes
- Prometheus: `up{namespace="tickguard"}` returns **2 series, both 1**. Targets were discovered through the ServiceMonitor, not configured by hand
- Grafana: the **TickGuard - Overview** dashboard appeared with no clicks, straight from Git

## Load test
1,500 normal requests plus 20 requests to `/delay/1` (1-second artificial latency):
| Panel | Idle | Under load |
|---|---|---|
| Request rate | ~0.5 req/s (health checks + scrapes) | peaks of **~18 and ~33 req/s** |
| Latency p50 | ~2 ms | **stays ~2 ms** |
| Latency p99 | 10–45 ms | spikes to **~2.2–2.3 s** |
| CPU by node | baseline | visible spike on every node |

**Why p99 shows about 2.3 s when the slow calls took 1 s:** Prometheus estimates percentiles from **histogram buckets**. The 1-second requests fall into a wide bucket (roughly 1–2.5 s), and `histogram_quantile` interpolates inside it. So the reading is an upper-bound estimate, not an exact value. For a latency-sensitive service, the fix is to choose bucket boundaries around the SLO (for example, finer buckets below 100 ms) so the estimate is accurate where it matters.

**Why the p50/p99 gap matters:** the median stayed flat while the tail exploded. In a trading system, the tail is what hurts (one slow order). This is why the dashboard plots both, and why future alerts will be on p99, not the average.

## Issues found and fixed
- Grafana "reset password" email never arrives: Grafana in Kind has no SMTP. The admin password comes from the `kube-prometheus-stack-grafana` Secret (or `grafana cli admin reset-admin-password` inside the pod). Local-only; EKS will source it from a secret store
- Prometheus API query from `curl` failed because `{}` in a URL triggers curl's globbing. Fixed with `curl -G --data-urlencode`

## Screenshots
- `screenshots/24-monitoring-helmreleases.png`: Flux installing all three releases
- `screenshots/25a-prometheus-podinfo-up.png`: `up{namespace="tickguard"}` = 2 × 1
- `screenshots/25-grafana-tickguard-dashboard.png`: dashboard at idle
- `screenshots/26-grafana-under-load.png`: dashboard under load (p50 flat, p99 spike)
- `screenshots/23c-podinfo-ui.png`: podinfo UI showing the message set in Git

## Next
- PrometheusRules as code: alert on p99 latency and on pods missing from the latency-critical pool
- Tune podinfo/service histogram buckets around the latency SLO
- Same stack on EKS via a `clusters/eks` overlay, with Grafana admin credentials from a secret store

# Evidence 08: Alerts as code, runbooks and chaos tests (2026-12-07)

Issue: #139 (part of #45). Branch: `feature/observability-alerts` → `develop`.

## What was added
| Piece | Detail |
|---|---|
| `PrometheusRule` `tickguard-alerts` | 5 alerts in 3 groups, deployed by Flux (`apps` layer, after the Prometheus CRDs exist) |
| kube-state-metrics | `metricLabelsAllowlist: nodes=[tickguard.io/pool]`, so Prometheus knows each node's pool (`kube_node_labels{label_tickguard_io_pool=…}`) |
| Runbooks | `docs/runbooks/`: one per alert (meaning → check → fix), linked from every alert's `runbook_url` |

| Alert | Condition | for | Severity |
|---|---|---|---|
| TickGuardHighP99Latency | p99 (5m) > 250 ms | 2m | warning |
| TickGuardLatencyPoolEmpty | no `tickguard` pods on a `latency-critical` node (pod↔node label join) | 1m | critical |
| TickGuardNoHealthyTargets | `sum(up{namespace="tickguard"})` < 1 (with `or vector(0)`, so a missing series still fires) | 1m | critical |
| TickGuardPodCrashLooping | > 3 restarts in 10m | 1m | warning |
| TickGuardNodeNotReady | node Ready=false | 2m | critical |

## Validation before deploy
- `promtool check rules`: **SUCCESS: 5 rules found**
- After Flux applied it: all 5 rules `health=ok`, `state=inactive`
- Pool labels visible: `tickguard-worker pool=general`, `tickguard-worker2 pool=latency-critical`

## Chaos test A: the hot path disappears
`kubectl -n tickguard scale deploy podinfo --replicas=0`
| Time | State |
|---|---|
| 10:00:43 | NoHealthyTargets → pending |
| 10:01:03 | LatencyPoolEmpty → pending |
| **10:01:23** | **both firing** (visible in Alertmanager with severity and runbook link) |

**Recovery, the GitOps way:** `flux reconcile helmrelease podinfo -n tickguard --force` restored the replica count declared in Git. 2 pods Running on `tickguard-worker2` within **7 s**; NoHealthyTargets resolved immediately, LatencyPoolEmpty resolved by **10:14:19**.

## Chaos test B: slow responses
240 sequential requests to `/delay/1` (1 s each):
| Time | State |
|---|---|
| 10:25:24 | TickGuardHighP99Latency → pending |
| **10:25:44** | **firing** |
| after traffic stopped | still firing until the 5-minute rate window drains, then resolves |

The alert stays firing for a few minutes after the slowness stops because it's calculated over a 5-minute window. That's deliberate: it stops one slow moment from flapping the alert on and off.

## Observations and next steps
- Alertmanager shows the alerts as **"Not grouped"**, plus **Watchdog** (always firing, proves the pipeline works). There's no notification route yet. Next: group by `alertname`/`severity` and send `critical` to email or Slack, with the SMTP or webhook secret from a secret store (#135).
- Each alert carries a `runbook_url`, so the on-call engineer lands on the right page straight from the alert.
- Thresholds (250 ms p99) are placeholders until the real service has an agreed latency SLO; bucket tuning is #143.

## Screenshots
- `screenshots/28-promtool-rules-ok.png`: promtool SUCCESS
- `screenshots/29-rules-loaded.png`: 5 rules healthy and inactive
- `screenshots/30a-alerts-pending-to-firing.png`: test A timeline
- `screenshots/30-alertmanager-firing.png`: Alertmanager with the critical alerts
- `screenshots/30b-alerts-recovered.png`: recovery after `flux reconcile`
- `screenshots/31a-p99-spike.png` / `31b-p99-alert-firing.png`: test B

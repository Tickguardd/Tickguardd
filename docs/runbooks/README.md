# TickGuard runbooks

One runbook per alert. Each alert's `runbook_url` points here.

| Alert | Severity | Runbook |
|---|---|---|
| TickGuardHighP99Latency | warning | [high-p99-latency](./high-p99-latency.md) |
| TickGuardLatencyPoolEmpty | critical | [latency-pool-empty](./latency-pool-empty.md) |
| TickGuardNoHealthyTargets | critical | [no-healthy-targets](./no-healthy-targets.md) |
| TickGuardPodCrashLooping | warning | [pod-crashlooping](./pod-crashlooping.md) |
| TickGuardNodeNotReady | critical | [node-not-ready](./node-not-ready.md) |

Rules live in `kubernetes/apps/base/alerts/tickguard-rules.yaml` and are deployed by Flux.

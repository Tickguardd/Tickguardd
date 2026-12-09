# TickGuardHighP99Latency (warning)

**Meaning:** the slowest 1% of requests take longer than 250 ms (5-minute window, held for 2 minutes). On a trading path, tail latency hurts more than the average.

## Check
1. Grafana → *TickGuard - Overview*: is p50 also up (everything slow) or only p99 (a few slow requests)?
2. CPU on the latency-critical node: `kubectl top nodes`, then `kubectl top pods -n tickguard`.
3. Are hot-path pods actually on the latency pool? `kubectl get pods -n tickguard -o wide`.
4. Recent change? `flux get helmreleases -n tickguard` and `git log` on `kubernetes/`.

## Fix
- CPU throttling: raise limits, or move to Guaranteed QoS (see #142).
- A bad release: revert the commit in Git; Flux rolls back.
- Noisy neighbour on the latency node: check taints/tolerations; only hot-path pods should tolerate the pool.

**Note:** p99 is estimated from histogram buckets; with wide buckets it can overstate the real value (see evidence 07, #143).

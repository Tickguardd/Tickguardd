# TickGuardNoHealthyTargets (critical)

**Meaning:** Prometheus cannot scrape any TickGuard pod. Usually the service is down; occasionally only monitoring is broken.

## Check
1. `kubectl get pods -n tickguard`: any Running and Ready?
2. Prometheus → Status → Target health → `podinfo`: error message?
3. `kubectl get servicemonitor -n tickguard` and `kubectl get svc -n tickguard`: still present and matching?
4. `flux get kustomizations` / `flux get helmreleases -A`: did a reconcile fail?

## Fix
- Pods gone: `flux reconcile helmrelease podinfo -n tickguard --force`.
- Pods up but not scraped: compare ServiceMonitor selector with Service labels; check NetworkPolicies.

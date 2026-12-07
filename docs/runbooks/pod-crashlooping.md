# TickGuardPodCrashLooping (warning)

**Meaning:** a TickGuard container restarted more than 3 times in 10 minutes.

## Check
1. `kubectl get pods -n tickguard`: RESTARTS column, STATUS (CrashLoopBackOff? OOMKilled?).
2. `kubectl logs <pod> -n tickguard --previous`: why the last run died.
3. `kubectl describe pod <pod> -n tickguard`: Last State reason, probe failures, OOMKilled.

## Fix
- OOMKilled: raise the memory limit in the HelmRelease values (Git), or fix the leak.
- Failing probes: check probe paths/timeouts against startup time.
- Bad config/image: revert the commit; Flux rolls back.

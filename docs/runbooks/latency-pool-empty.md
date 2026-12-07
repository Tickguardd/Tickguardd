# TickGuardLatencyPoolEmpty (critical)

**Meaning:** no TickGuard pods are running on the `latency-critical` node pool. The hot path is either down or running somewhere it shouldn't.

## Check
1. `kubectl get nodes -L tickguard.io/pool`: does a latency-critical node exist and is it Ready?
2. `kubectl get pods -n tickguard -o wide`: are pods Pending? On which node?
3. Pending pods: `kubectl describe pod <name> -n tickguard` → Events (taint not tolerated? insufficient CPU?).
4. Replicas: `kubectl get deploy -n tickguard`: was it scaled to 0?

## Fix
- Node missing/NotReady (EKS): check the node group in the console or `aws eks describe-nodegroup`; see node-not-ready.md.
- Scaled to zero by hand: `flux reconcile helmrelease podinfo -n tickguard --force` to restore the desired state from Git.
- Insufficient capacity: scale the latency node group, or reduce requests.

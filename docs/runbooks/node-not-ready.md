# TickGuardNodeNotReady (critical)

**Meaning:** a Kubernetes node has not been Ready for 2 minutes. If it's the latency-critical node, expect TickGuardLatencyPoolEmpty next.

## Check
1. `kubectl get nodes -L tickguard.io/pool`: which node, which pool?
2. `kubectl describe node <node>` → Conditions (MemoryPressure, DiskPressure, kubelet stopped posting status).
3. EKS: `aws eks describe-nodegroup --cluster-name tickguard-dev --nodegroup-name <ng>`; spot interruption on the general pool?
4. Kind (local): `docker ps` (is the node container running?) and the inotify limits (see evidence 06).

## Fix
- EKS: let the managed node group replace the node, or cordon + drain and terminate the instance.
- Kind: `make down && make up && make flux-up BRANCH=…`.

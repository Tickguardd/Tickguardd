# Evidence 01: Local environment (2026-11-26 00:53)

## Tool check
```
ok      docker
ok      kubectl
ok      kind
ok      helm
ok      terraform
ok      flux
ok      aws
ok      tflint
ok      trivy
ok      docker daemon
Docker Compose version 2.40.3+ds1-0ubuntu1~24.04.1
kind v0.33.0 go1.26.7 linux/amd64
Terraform v1.15.8
TFLint version 0.66.0
Version: 0.76.2
```

## Kind cluster nodes and pools
```
NAME                      STATUS   ROLES           AGE   VERSION   POOL
tickguard-control-plane   Ready    control-plane   32m   v1.37.0   
tickguard-worker          Ready    <none>          31m   v1.37.0   general
tickguard-worker2         Ready    <none>          31m   v1.37.0   latency-critical
```

## Latency-critical taint
```
Taints:             tickguard.io/pool=latency-critical:NoSchedule
```

## Floci (local AWS)
```
NAMES             IMAGE               STATUS                    PORTS
tickguard-floci   floci/floci:2.5.0   Up 20 minutes (healthy)   0.0.0.0:4566->4566/tcp, [::]:4566->4566/tcp
```

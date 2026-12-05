.RECIPEPREFIX = >
SHELL     := /bin/bash
CLUSTER   := tickguard
LOCAL_DIR := infrastructure/local
TF_LOCAL  := infrastructure/terraform/environments/local
LOCAL_AWS := AWS_ENDPOINT_URL=http://localhost:4566 AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=eu-west-2
TOOLS     := docker kubectl kind helm terraform flux aws tflint trivy

.PHONY: doctor up down status local-plan local-apply

doctor:
> @for t in $(TOOLS); do command -v $$t >/dev/null && echo "ok      $$t" || echo "MISSING $$t"; done
> @docker info >/dev/null 2>&1 && echo "ok      docker daemon" || echo "MISSING docker daemon (start Docker Desktop)"

up:
> kind get clusters | grep -qx $(CLUSTER) || kind create cluster --config $(LOCAL_DIR)/kind-config.yaml
> kubectl taint nodes $(CLUSTER)-worker2 tickguard.io/pool=latency-critical:NoSchedule --overwrite
> docker compose -f $(LOCAL_DIR)/compose.yaml up -d
> @echo "Waiting for Floci..."; until $(LOCAL_AWS) aws s3 ls >/dev/null 2>&1; do sleep 2; done; echo "Floci ready"

down:
> kind delete cluster --name $(CLUSTER)
> docker compose -f $(LOCAL_DIR)/compose.yaml down -v

status:
> kubectl get nodes -L tickguard.io/pool
> docker ps --filter name=tickguard-floci

local-plan:
> cd $(TF_LOCAL) && terraform init -input=false && terraform plan

local-apply:
> cd $(TF_LOCAL) && terraform apply -auto-approve

# ---- Flux GitOps (public repo: Flux pulls over HTTPS, no credentials needed) ----
BRANCH ?= develop
.PHONY: flux-up flux-status flux-down

flux-up:
> flux check --pre
> flux install --components-extra=image-reflector-controller,image-automation-controller
> flux create source git tickguard --url=https://github.com/Tickguardd/Tickguardd --branch=$(BRANCH) --interval=1m
> flux create kustomization cluster --source=GitRepository/tickguard --path=./kubernetes/clusters/kind --prune=true --interval=5m
> @echo "Flux is tracking branch '$(BRANCH)'. Watch: make flux-status"

flux-status:
> flux get sources git
> flux get kustomizations
> flux get helmreleases -A

flux-down:
> flux uninstall --silent

# ADR-0006: Flux GitOps, pulling the public repo over HTTPS

- **Status:** Accepted
- **Date:** 2026-12

## Context
Deployments should come from Git, not from laptops running kubectl. Branch protection must stay intact.

## Decision
Flux pulls this (public) repo over HTTPS with no credentials and never pushes. Layout: `clusters/<env>` → `infrastructure` (namespaces, metrics-server, monitoring) → `apps` (dependsOn infrastructure). Environment differences are Kustomize overlays (e.g. `infrastructure/kind`).

## Consequences
- No deploy keys or tokens to manage; branch protection unaffected.
- A git push changes the cluster within about a minute (evidence 06); a manual change is reverted by `flux reconcile` (evidence 08).
- If the repo ever goes private, Flux needs a read-only deploy key.

# ADR-0007: Documented Trivy exceptions with expiry

- **Status:** Accepted
- **Date:** 2026-12

## Context
Trivy flags two CRITICAL defaults in the EKS module: public API endpoint (AWS-0040) and node egress 0.0.0.0/0 (AWS-0104). Silencing scanners hides risk; failing every build blocks progress.

## Decision
Accept both **for aws-dev only**, in `infrastructure/terraform/.trivyignore`, each with its mitigation and an **expiry date** (2027-05-31). Public endpoint is limited to admin /32s; private endpoint on; IAM auth required.

## Consequences
- CI stays green without hiding the findings.
- Expiry forces a re-review.
- Production plan: private endpoint via VPN/SSM; interface endpoints and an egress allow-list.

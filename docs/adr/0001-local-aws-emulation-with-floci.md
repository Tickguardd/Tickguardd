# ADR-0001: Test Terraform against Floci before real AWS

- **Status:** Accepted
- **Date:** 2026-12

## Context
Every Terraform change needs fast, free feedback. Running plan/apply against real AWS on every PR costs money and needs credentials in CI.

## Decision
Run a local AWS emulator (Floci, pinned version) in Docker on laptops and as a GitHub Actions service container. The `terraform-local` pipeline runs fmt, tflint, Trivy, init/validate/plan/apply and an idempotency re-plan against it on every PR.

## Consequences
- Zero-cost, credential-free CI for most module logic.
- Emulator gaps (IAM not enforced, no real networking/EKS) mean real AWS is still needed for validation: that's the job of the approval-gated aws-dev pipeline.
- Floci version pinned so CI is reproducible.

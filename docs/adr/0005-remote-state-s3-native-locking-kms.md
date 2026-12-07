# ADR-0005: Remote state in S3 with native locking and a KMS key

- **Status:** Accepted
- **Date:** 2026-12

## Context
Terraform state contains resource details and sometimes secrets; two people and CI must never write it at the same time.

## Decision
State in a versioned S3 bucket encrypted with a customer-managed KMS key (rotation on, S3 bucket key), public access blocked, S3-native locking (`use_lockfile`), no DynamoDB table. The bootstrap stack's own state was migrated into the bucket after creation.

## Consequences
- Fixes Trivy AWS-0132; full audit of decrypts via CloudTrail.
- KMS key costs about $1/month.
- One fewer moving part than DynamoDB locking.

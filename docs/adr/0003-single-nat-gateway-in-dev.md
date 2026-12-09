# ADR-0003: One NAT gateway in aws-dev

- **Status:** Accepted
- **Date:** 2026-12

## Context
A NAT gateway per AZ is the resilient choice but triples a fixed hourly cost for an environment that runs a few hours at a time.

## Decision
aws-dev uses a single NAT gateway, plus a free S3 gateway endpoint so ECR image layers bypass the NAT.

## Consequences
- Lower cost; acceptable for dev.
- An AZ outage would cut egress for the other AZs; production uses one NAT per AZ (one variable: `single_nat_gateway = false`).

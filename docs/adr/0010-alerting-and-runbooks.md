# ADR-0010: Alerts as code on tail latency, with runbooks

- **Status:** Accepted
- **Date:** 2026-12

## Context
For a trading path, averages hide the problem: tail latency and the hot path's placement matter most.

## Decision
PrometheusRules in Git (deployed by Flux): p99 latency, latency pool empty, no healthy targets, crash-looping, node not ready. Every alert has a `runbook_url` into `docs/runbooks/`. Rules are checked with `promtool` before deploy and chaos-tested on Kind.

## Consequences
- Both critical alerts fired within ~40 s of a simulated outage (evidence 08).
- p99 is a histogram estimate; bucket boundaries must be set around the latency SLO (#143).
- Notification routing (email/Slack) is follow-up work.

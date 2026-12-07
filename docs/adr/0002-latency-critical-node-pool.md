# ADR-0002: Separate, tainted latency-critical node pool

- **Status:** Accepted
- **Date:** 2026-12

## Context
Trading hot-path services must not share CPU with noisy workloads (monitoring, batch, general apps).

## Decision
Two node pools everywhere (Kind and EKS): `general` and `latency-critical`. The latency pool is labelled `tickguard.io/pool=latency-critical` and tainted `NoSchedule`; hot-path pods need both a nodeSelector and a toleration. On EKS the latency pool is on-demand, compute-optimised (`c6i.large`); general is spot.

## Consequences
- Noisy neighbours are kept off the hot path by default.
- Placement is observable: `TickGuardLatencyPoolEmpty` alerts if the hot path has no pods there.
- With a single latency node, a PDB blocks drains (evidence 09). Production needs >= 2 latency nodes plus topology spread.

# ADR-005: Digest-Bound Delivery Authority (`DELIVERY.json` / `check-delivery.ps1`)

## Status
Accepted

## Context
Previously, Android release readiness relied on manual execution of ~12 runbook commands and reading `UX-REVIEW-*.md` prose, with no machine-checked source digest binding G0–G8 together. Any `.bas`/`.b4a`/`Files/` edit after screenshot capture could leave stale artifacts looking green.

## Decision
1. Port the machine delivery contract (`skills/b4x-verify/references/lib/Evidence.psm1` and `check-delivery.ps1`) plus single pipeline runner (`skills/b4x-orchestrator/references/run-pipeline.ps1`).
2. `run-pipeline.ps1` is the sole writer of `<AppFolder>/.agent/DELIVERY.json`; `check-delivery.ps1` is the sole reader and delivery authority.
3. Source digest hashes `.b4a`, `.bas`, `Files/`, and `contract/` (excluding `Objects/`, `ux-review/`, `.agent/`, `contract/contract.index.json`); post-run source edits return `STALE` (exit 1).

## Consequences
- G8 delivery is a deterministic `exit 0` (`DELIVERABLE`) rather than a manual checklist.
- Tested on every CI run via `tools/test-delivery-evidence.ps1`.

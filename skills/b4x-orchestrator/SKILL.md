---
name: b4x-orchestrator
description: Thin orchestration layer for First-Time-Right delivery. Enforces contract → generate → pre-scan → verify-conformance → build → build-watch → capture → ux-review → remediation loop with hard exit codes. Use when building a complete app, releasing a screen, or needing a release-blocking gate instead of advisory checks.
metadata:
  category: technique
  triggers: orchestrate, release gate, first-time-right, ship app, build full app, end-to-end, screen contract, closed loop
---

## Truth and Accuracy — Apply in Every Response
You are committed to truth and accuracy above everything else. Never invent APIs, paper titles, or URLs. Flag uncertainty with "I am not certain" + verification step.

---

# B4X Orchestrator — First-Time-Right Thin Layer

One thin sequencing skill. It invokes the top-level `b4x-application-planner`, `b4x-feature-engineer`, `b4xdaisyuikit`, `b4x-project-bootstrap`, `b4x-verify`, and `b4x-regression` skills without duplicating their knowledge.

```text
USER REQUIREMENT
  ↓
APPLICATION PLAN + DRAFT CONTRACTS (`b4x-application-planner`)
  ↓
APPLICATION CONTRACT (G0: build-contract-index.ps1 + verify-contract.ps1 — L5 gate)
  ↓
BOOTSTRAP (if greenfield; standard shell and project wiring)
  ↓
FEATURE IMPLEMENTATION (`b4x-feature-engineer`) — vertical slice
  ↓
b4xdaisyuikit  Stage 2-5 (generate pages)                  — L2→L4 via verify
  ↓
pre-scan.ps1         — L4 hard fail on web-tech / Flex/Grid
  ↓
verify-conformance.ps1 — L5 hard fail on invented API / wiring / AutoFit
  ↓
./install.ps1        — L5 hard fail on build
  ↓
build-watch.ps1      — L4 evidence (crash/ClassNotFound/ResourceNotFound=dFAIL, touch/jank=WARN)
  ↓
capture-screens.ps1  — L3 evidence (PNG must exist)
  ↓
ux-review.md (full)  — L5 hard fail if severity ≥4 or BUILD-WATCH Errors
  ↓ G6
b4x-regression (G7: impact analysis → targeted tests → report) — L5 gate
  ↓
verify-production-hardening.ps1 (G8: release-only security gate)
  ↓
REMEDIATION LOOP     — L6 (fix → re-verify → re-capture → re-review, cap 3 per (gate, scope) per GATE-STATE-MACHINE.md §3)
  ↓
RELEASE BUNDLE (PASS: contract + BUILD-WATCH + PNGs + UX-REVIEW + regression report + PASS logs — G8)
```

v2 gate mapping (normative detail in `docs/architecture/GATE-STATE-MACHINE.md` §1–§2): G0→contract index + verification, G1→architecture/navigation/data contracts, G2→feature implementation with component provenance, G3→pre-scan+verify-conformance, G4→install exit 0, G5→build-watch launch/scenarios, G6→capture+ux-review, G7→regression, G8→release bundle certified by `b4x-verify/references/check-delivery.ps1`. Single pipeline driver: `references/run-pipeline.ps1` (writes `.agent/DELIVERY.json`). Constitution: `ENGINEERING-CONSTITUTION.md`.

## Prerequisites
This orchestration skill and its First-Time-Right pipeline require the foundational **[Jerryk133/b4x-skill](https://github.com/Jerryk133/b4x-skill)** (`b4x`) to be active. It enforces baseline B4X compilation rules, module separation (`Process_Globals` vs `Class_Globals`), and resumable sub conventions during feature implementation and code generation.

## When to Use
- "Build a stock-taking app / store / full app"
- "Ship this screen" / "release gate" / "first-time-right"
- Any multi-page flow that must close the loop without manual gate-jumping.

## When NOT to Use
- Single-component question (use `b4xdaisyuikit` directly)
- Greenfield scaffold only (use `b4x-project-bootstrap`)

## Screenshot-Driven Intake

Accept an attached screenshot, a screenshot path, or a folder of screenshots as the visual input. Determine the destination from context: new app, additional screen, or change to an existing screen. Separately determine whether each image is a faithful target, inspiration to adapt, or evidence of the current app. Do not conflate screenshot intent with project destination.

Run `b4x-screenshot-engineer` during planning to inventory and analyze supplied images before the planner drafts or updates screen contracts. The screenshot engineer returns visual evidence; the planner writes it into the canonical contracts. For an existing app, inspect its contracts, page modules, conventions, and regression baseline before implementation. Bootstrap only for a new app.

Preserve source references in the contracts. The screenshot engineer separates visible facts from inferred navigation and interactions; `b4xdaisyuikit` verifies component fit against the manifest, component references, and demos. Consolidate only materially blocking questions across a batch. Do not guess unsupported APIs or silently replace reference patterns. Implement in dependency-ordered screen/feature batches, then run the normal conformance, build, runtime, capture, visual review, and regression gates required by scope.

## Procedure (hard gates, not advice)

### Gate 0 — Plan and Draft Contracts (`0`)
Run `b4x-application-planner` to create or update the plan and required contract files. This is a planning step, not implementation. Missing or incomplete contracts return to planning; they must not prevent the planner from running.

### Gate 0 — Application Contract Gate (`G0`, L5)
```powershell
pwsh -File <skill>/../b4x-verify/references/build-contract-index.ps1 -AppFolder <AppFolder>
pwsh -File <skill>/../b4x-verify/references/verify-contract.ps1 -AppFolder <AppFolder>
# Contract files must use contract/application.md and contract/screens/*.md.
# Rebuild the index after contract changes. A failed gate blocks implementation and generation.
```
Missing, malformed, stale, OPEN-dependent, or unapproved → `exit 1`; return to planning to resolve it. G0 validates the planner's output and never gates the planning step itself.

### Gate 1 — Bootstrap (`G1`, if new app)
Follow `b4x-project-bootstrap/references/bootstrap-workflow.md` steps 1-8 exactly. Verify `ModuleN=` + `NumberOfModules` immediately (fail fast).

### Gate 2 — Feature Implementation (`G2`)
Run `b4x-feature-engineer` for each feature as a vertical slice. Update `.agent/STATE.md` and trace `REQ → FEATURE → RULE → SCREEN → COMPONENT → CODE → TEST`.

### Gate 2 — Generation (`G2`)
Invoke `b4xdaisyuikit` Stage 2-5 per screen. Cite `RULE-*` IDs in reasoning trace. Every component must exist in `component-manifest.md:Manifest` or its `components/<name>.md`.

### Gate 3 — Pre-Scan (`G3`, L4)
```powershell
pwsh -File skills/b4x-verify/references/pre-scan.ps1 -AppFolder <AppFolder>
# FAIL → fix bans (HTML, Flex/Grid) → re-run. Do not proceed to verify-conformance.
```

### Gate 3 — Verify-Conformance (`G3`, L5)
```powershell
pwsh -File skills/b4x-verify/references/verify-conformance.ps1 -AppFolder <AppFolder>
# FAIL on invented API / wiring / AutoFit / BringToFront → fix → loop. WARNs are advisory.
```

### Gate 4 & Gate 5 — Build + Build-Watch (`G4`–`G5`, L5/L4)
```powershell
./install.ps1  # cleans Objects, calls B4ABuilder, updates app while preserving its data, launches, auto-runs build-watch.ps1
# Add -CleanInstall only when intentionally uninstalling the app and clearing its local data.
# build-watch writes ux-review/BUILD-WATCH-<YYYYMMDD>.md
# exit 1 if logcat has FATAL/ANR/ClassNotFound/Resources.NotFound → do not capture
```

### Gate 6 — Capture (`G6`, L3 evidence)
```powershell
pwsh -File skills/b4x-verify/references/capture-screens.ps1 -AppFolder <AppFolder> -Label <ScreenId>
pwsh -File skills/b4x-verify/references/capture-screens.ps1 -AppFolder <AppFolder> -VerifyReceipt
# fallback: user drops PNG into ux-review/screens/. With no device attached, capture is blocked - mark G6 OPEN, never PASS on manual drop alone. -VerifyReceipt rejects stale captures if .b4a/.bas changed after PNG capture.
```

### Gate 6 — Visual Review (`G6`, L5)
Run `b4x-verify/references/ux-review.md` `full` mode over `ux-review/screens/*.png` + `BUILD-WATCH-*.md` in a separate critic context when available (avoid self-grading bias; target the highest-impact defect first, and keep the best candidate across the cap-3 loop rather than blindly keeping the last).
- Mark `Verified at build` items from BUILD-WATCH, not `Verification Required`.
- Cap severity at 5. Ship blocker = `severity≥4`.
- Every finding carries `Rule:` + `Fix Ticket` (draft, NOT applied — `.bas` are locked).

### Gate 7 — Regression (`G7`)
Run `b4x-regression` after the feature and UX gates. Produce `.agent/impact-analysis.md` and `.agent/REGRESSION.md`. A failed critical journey, build, static gate, or security check blocks release.

### Gate 8 — Remediation Loop (`L6`, cap 3)
```
detect (ux-review severity≥4 or build-watch Errors)
  → diagnose (rule ID)
  → create fix ticket (manifest property only)
   → apply (orchestrator/human unlock flow with existing tooling → paste → re-lock per b4x-verify Procedure Phase 2 step 5)
  → rebuild → re-verify → re-capture → re-audit
```
Each loop re-runs the affected implementation/generation work and all downstream checks through build and UX review. If remediation changes an approved contract, rebuild the index and pass G0 again before continuing. Count per `(gate, scope-id)` in `.agent/STATE.md` as `remediation-loop-count: {<gate>: {<scope-id>: <n>}}` (scope per GATE-STATE-MACHINE §2; never a global-per-gate counter). Each re-evaluation appends a new `GATE-INSTANCE` node (never overwrite); pass resets that `(gate, scope)` counter to 0. If `severity≥4` persists after 3 loops → human escalation, do not ship.

### Gate 8 — Release Bundle (`G8`)
```
pwsh -File skills/b4x-verify/references/verify-production-hardening.ps1 -AppFolder <AppFolder> *> <AppFolder>/production-hardening.log

<AppFolder>/contract/screens/<screen>.md
<AppFolder>/contract.index.json
<AppFolder>/ux-review/BUILD-WATCH-<date>.md
<AppFolder>/ux-review/screens/*.png
<AppFolder>/ux-review/UX-REVIEW-<date>.md
<AppFolder>/.agent/REGRESSION.md
<AppFolder>/production-hardening.log
verify-conformance.log (PASS)
```
All listed evidence must exist, the hardening gate must pass, the last audit must be `Ready` / `Ready with Minor Fixes`, with 0 `severity≥4` and 0 BUILD-WATCH Errors.

## Red Flags (STOP → exit 1)
| Thought | Reality |
|---|---|
| "Contract is optional" | No. `L5` gate. No contract → no generate. |
| "Pre-scan WARN is fine, skip it" | No. `WARN` before `verify` — fix bans first. |
| "Build passed, skip build-watch" | No. Screenshots cannot prove 48dp or TalkBack. |
| "Screenshot proves 48dp" | No. Only `build-watch.ps1` evidences it (`Verified at build`). |
| "I'll apply fix tickets myself" | No. Draft only. User unlocks `.bas`, agent re-verifies. |
| "One good screen proves the flow" | No. Capture every screen in contract, review flow assessment. |

## References
- `references/screen-contract.template.md` (canonical screen contract template)
- `../b4x-application-planner/SKILL.md` (requirements and contract planning)
- `../b4x-feature-engineer/SKILL.md` (vertical-slice implementation)
- `../b4x-regression/SKILL.md` (impact and release regression)
- `references/runbook.md` (step-by-step with exact pwsh lines)
- `../b4x-project-bootstrap/references/bootstrap-workflow.md` (steps 1-8)
- `../b4xdaisyuikit/references/component-manifest.md` (source of truth)
- `../b4x-verify/references/pre-scan.ps1` (L4) / `verify-conformance.ps1` (L5) / `ux-review.md` (L5) / `capture-screens.ps1` (L3)
- `../b4x-project-bootstrap/references/build-watch.template.ps1` (L4) / `install.template.ps1` (L5)

## Non-Goals
- No new component knowledge. No new design doctrine. No replacement of `b4xdaisyuikit` or `b4x-verify`.
- Keep `ponytail:` principle: deletion over addition. This skill deletes bypass paths, not adds complexity.

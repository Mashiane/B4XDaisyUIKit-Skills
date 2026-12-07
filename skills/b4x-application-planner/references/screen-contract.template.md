# Screen Contract: <SCREEN-ID> <NAME>
<!-- Canonical application contract. Stored at contract/screens/<screen>.md. Emits per docs/contracts/CONTRACT-SCHEMA.md §4.8. Sole canonical copy (nested mirror removed 2026-09-15, see DECISIONS.md). -->

---
id: <SCREEN-###>
status: DRAFT
version: 1
last-updated: <ISO date>
depends-on: [<FEATURE-###>]
---

## SCREEN-003: <name>
- feature: FEATURE-002
- journey: <user journey ID or name>
- navigation-in: [SCREEN-001]
- navigation-out: [SCREEN-004]
- components:
  - COMPONENT-B4XDaisyButton — usage: <what for> — provenance-checked: yes/no
- states-handled: [LOADING, POPULATED, EMPTY, ERROR]
- tests: [TEST-008]

## Purpose

## Feature

<FEATURE-###> — must match exactly one parent feature (schema §6.5).

## User Journey

## User Goal

## Visual Direction

- Relationship to existing system: inherit | extend | replace — <name the system or source screen; replacement requires an approved redesign>
- Design routes considered: <for a new app direction, name three distinct product-specific concepts, not palette variants; for an inherited direction, link/name the approved route>
- Chosen route and reason: <selected concept and why it serves the user, task, and product character>
- User and operating context: <primary task, frequency, and usage conditions>
- Visual character: <intended feel, three concrete adjectives, and the visual devices that express them>
- Hero moment: <memorable first-view element or interaction that expresses product value or makes a meaningful task satisfying>
- Composition: <focal point, supporting regions, and deliberate contrast in scale, color, shape, density, imagery, or surface>
- Hierarchy and density: <primary information/action, supporting content, and density level>
- Native visual system: <semantic theme roles, typography, spacing, and surfaces using supported tokens>
- Interaction and states: <feedback/motion purpose, signature interaction if any, and how required states retain the direction>
- Guardrails: <brand/product decisions to preserve and visual treatments to avoid>

## Design Reference

- Source image(s): <attachment name/path or none>
- Viewport: <dimensions/device when known; otherwise unknown>
- Observed: <visible hierarchy, legible content, styling, controls, and important icons/assets>
- Inferred / open: <behavior or details the reference does not establish>
- Framework / asset gaps: <patterns without a verified component or recipe, or important missing assets; none if applicable>

## Entry Conditions

## Exit Conditions

## Information Hierarchy

List components in mount order. Every component must exist in the Level-3 manifest.
Only verified B4XDaisyUIKit APIs. COMPONENT-<Name> normalizes to manifest class
B4XDaisy<Name> (schema §2). `provenance-checked: yes` required before APPROVED.

| # | Component | Props / Variant | API source |
|---|---|---|---|

## Navigation & Architecture

- Page architecture: `ARCH-01` through `ARCH-10` from `page-architectures.md`.
- Route and back behavior:
- Entry and exit points:

## Actions / Events

| Action | Source | Expected effect |
|---|---|---|

## States

- [ ] Initial
- [ ] Loading
- [ ] Populated
- [ ] Empty
- [ ] Error
- [ ] Retry
- [ ] Submitting
- [ ] Success
- [ ] Unauthorized
- [ ] Offline

## Validation

## Form Keyboard & Focus Order

Complete when the screen contains `B4XDaisyInput`; otherwise mark N/A.

| Order | Control | Soft-keyboard action | Enter / next target | Hardware Tab target | Notes (multiline, conditional, final action) |
|---|---|---|---|---|---|

Use each input's B4X variable name in `Control`; record the exact `ImeOptions`
value and explicit Enter target/action. Keep these entries aligned with
`ux-review/IME-VERIFICATION.json` so the static gate can compare them.

- IME viewport behavior: <tested device/OS/keyboard or Verification Required>
- TalkBack focus behavior: <tested device/OS or Verification Required>

## Data Dependencies

## Companion Libraries & Chart Requirements

Record any non-B4XDaisyUIKit companion libraries required by this screen (or mark `None`).

- Companion library: `None` | `SithasoMPACharts` (requires `LibraryN=sithasompacharts` + `#AdditionalJar: mpChartLib` + `#AdditionalJar: kotlin-stdlib-2.0.21`)
- Companion skill availability: <installed path or `OPEN — ask user for SithasoMPACharts-Skills`>
- Local Additional Libraries verified (`SithasoMPACharts.jar`, `SithasoMPACharts.xml`, `mpChartLib.jar`, `kotlin-stdlib-2.0.21.jar`): <yes / no / N/A>
- Summary fallback approved by user (only if substituting `B4XDaisyRadialProgress` / `B4XDaisyProgress` / `B4XDaisyStat` instead of a real chart): <N/A or decision ref>

## Accessibility

- Touch targets are at least 48dip where interactive.
- Interactive views have text or a content description.
- Contrast and runtime-only claims are verified through build and UX evidence.

## Acceptance Criteria

- [ ] `pre-scan.ps1` passes.
- [ ] `verify-conformance.ps1` passes.
- [ ] Build and build-watch pass.
- [ ] Required screenshots exist.
- [ ] UX review has no severity 4 or 5 findings.

## Visual Review Criteria

- <observable screenshot evidence that confirms the intended hierarchy, visual character, and task clarity; avoid taste-only criteria>

## Rule Trace

`RULE-SETUP-004, RULE-LAYOUT-001, RULE-LAYOUT-003, RULE-INTERACT-001, RULE-STATE-001, RULE-CODE-002`

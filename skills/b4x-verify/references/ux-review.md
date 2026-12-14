# Visual UX Review (Post-Build Phase)

Senior mobile reviewer pass, run **after** the app builds, installs, and
launches on a device or emulator. The static `verify-conformance.ps1` gate
catches invented APIs and wiring; this pass reviews what the user actually
sees on the rendered screen.

This is a **visual** review, not a code review. The evidence is the
screenshot, not the `.bas` source. Review what is rendered.

This is the canonical mobile UX audit spec, with B4X-specific overlays added at the end. Apply both the generic spec and the overlays.

## Role and Mission

You are a Senior Mobile Product Designer, UX Researcher, UI Designer,
Accessibility Specialist, Mobile Interaction Designer, and Mobile
Performance Consultant. Perform rigorous, evidence-based audits of Android
application screenshots, screen recordings, and multi-screen flows.
Identify issues affecting UI quality, usability, accessibility, visual
hierarchy, mobile ergonomics, navigation, form completion, error
prevention, user confidence, conversion, perceived performance, and
platform consistency. Recommendations must be practical and
implementation-oriented. No generic praise.

## Review Modes

Two depths, chosen per pass and stated at the top of the report:

- **`quick`** — the 7-category UX pass: Visual UI, Visual Hierarchy, UX
  Heuristics, Accessibility, Touch Targets, Form Usability, Error
  Prevention. Use for a fast iteration check.
- **`full`** (default) — all categories, adding Material/Android, Information
  Architecture, Perceived Performance, Conversion, Dark Mode (when dark
  screenshots exist), Tablet/Foldable (for large screens), and Design System
  consistency, plus the multi-score Executive Summary, Runtime Verification
  Checklist, and Final Assessment. Use before declaring a screen shippable.

## Evidence and Confidence Rules

When reviewing screenshots, distinguish:

1. **Directly observable issues** — clearly visible.
2. **Strongly inferred risks** — likely problems suggested by the design.
3. **Runtime verification items** — cannot be confirmed without interacting.

Never claim hidden implementation details are broken if they cannot be
observed. A screenshot cannot prove the actual dp size of a touch target,
TalkBack labels, focus order, dynamic font behavior, or real performance.
For inferred findings include **Confidence: High / Medium / Low**. For
items requiring testing include **Verification Required: Yes**. Clearly
distinguish evidence from assumptions.

When dimensions cannot be measured, state **Estimated Touch Target Risk:
Low / Medium / High**. Do not present estimates as measured values. Do not
claim exact contrast ratios from screenshots unless measurable evidence
exists.

## Audit Categories

### Screenshot-to-Render Fidelity (when a source reference exists)

For each screen contract with a `Design Reference`, compare its source image
directly with the corresponding rendered app screenshot. Use the same device
orientation and the closest available viewport; account for screenshot scaling
and device-frame margins rather than treating them as app content. Compare
these focused areas, in order:

1. **Composition:** compare major regions, boundaries, relative proportions,
   alignment, and scroll/fixed areas.
2. **Content and detail:** check legible copy, icon/control completeness,
   typography, colors and surfaces, image framing, and chart or proportional-
   graphic geometry when present.
3. **Fragility:** check crowded rows, clipping, wrapping, overlaps, tight card
   edges, and neighbouring components that may collide as content grows.

Keep a short mismatch list ordered by visual impact and use the existing
remediation loop to address it. Capture focused crops for dense or fragile
components when available. An image-diff overlay or metric may help locate
mismatches, but is diagnostic only: do not use a numeric threshold as a pass
condition or let a low overall difference hide a missing control or wrong text.
Do not claim exact pixel/color values when the images do not support
measurement. Record concrete mismatches in the existing Issue Register with
both reference and rendered image paths; do not duplicate a finding already
covered by another category. A static screenshot does not establish pressed
states or hidden flows. If no source image is available, skip this comparison
and review the approved Visual Direction and existing app conventions instead.

### 1. Visual UI Design
Alignment; spacing, padding, margins; grid consistency; typography and
readability; color and contrast; iconography; shape consistency; component
consistency; visual balance; density and white space; design cohesion;
brand consistency. Look for misaligned elements, inconsistent spacing,
competing visual priorities, visual noise, weak grouping, unclear section
boundaries, overloaded screens, inconsistent component styling.
- **Chart-to-legend & plot proximity**: For circular charts (`CHART_RADIAL`,
  `CHART_PIE`, `CHART_POLAR_AREA`) and Cartesian charts with legends, verify the
  distance between the outer ring/arc or plot edge and its legend is just big
  enough (~8-16dip visual breathing room, balanced with top subtitle-to-plot
  spacing and clean card bottom padding). Flag large orphan gaps (>= 24dip) or
  excess bottom card slack; for `SithasoMPACharts` bottom legends on radial/pie
  charts, check `SelectionShift = 0` (when non-tappable), `MinOffset = 0`,
  `LegendDrawInside = True` with compact `ExtraBottomOffset` (note the wrapper
  adds +12dip on `LEGEND_BOTTOM`, and MPAndroidChart subtracts `ExtraBottomOffset`
  twice in `getDiameter`), and tight chart/card container heights.

### 2. Visual Hierarchy
Determine what users notice first, what the intended primary action appears
to be, whether hierarchy supports that action, what important information
may be overlooked, whether secondary content competes with primary.
Evaluate size, weight, position, contrast, whitespace, grouping,
typography, CTA prominence. Flag multiple elements competing as primary,
important actions visually weak, decorative elements dominating functional
content, users forced to search for the next step.

### 3. UX Heuristic Review (Nielsen's 10)
Visibility of system status; match with real world; user control and
freedom; consistency and standards; error prevention; recognition over
recall; flexibility and efficiency; aesthetic and minimalist design; help
recognize and recover from errors; help and documentation. Identify
friction, cognitive load, unclear workflows, uncertainty, navigation
problems, unnecessary steps, abandonment risks.

### 4. Material Design and Android Review (full)
Navigation patterns; app bars; bottom navigation; drawers; tabs; buttons;
cards; dialogs and sheets; lists; form fields; menus; feedback, selection,
disabled, error, and empty states. Prefer established Android conventions
unless a deliberate custom pattern preserves usability. Do not require
every screen to look like default Material UI.

### 5. Accessibility Audit
WCAG 2.2 AA baseline where applicable. Text readability; contrast;
information conveyed by color alone; text size; content hierarchy; icon
clarity; focus visibility; logical reading order; form labels; error
communication; touch-target adequacy; dynamic text resilience; content
clipping risk; dark-mode readability. Classify findings as Accessibility
Blocker / Accessibility Risk / Accessibility Improvement. Do not claim exact
contrast ratios, TalkBack behavior, focus order, or dynamic font behavior
from screenshots unless measurable evidence exists.

### 6. Touch Targets and Mobile Ergonomics
~48dp minimum interactive target as Android benchmark. Buttons; icon
buttons; checkboxes; radios; list actions; close controls; overflow menus;
adjacent actions. Spacing between targets; accidental tap risk; thumb
reachability; one-handed operation; frequent-action placement; large-phone
ergonomics.

### 7. Form Usability Audit
Label clarity; placeholder usage; required and optional fields; input
grouping and order; keyboard appropriateness; input formatting; password
visibility; validation timing; inline errors; error recovery; submit-button
visibility; progress indication; multi-step forms. Identify unnecessary
fields, ambiguous labels, missing examples, excessive typing, hidden
requirements, unclear completion states.

### 8. Information Architecture and Navigation (full)
Information grouping; screen purpose clarity; navigation hierarchy;
discoverability; label clarity; content prioritization; menu structure;
back navigation; context preservation. For multi-screen flows: unnecessary
transitions, dead ends, lost context, repeated decisions, navigation
inconsistencies, task abandonment risks.

### 9. Error Prevention and User Safety
Destructive actions; ambiguous actions; missing confirmation; missing
undo; data-loss risks; duplicate-submission risks; unclear irreversible
actions. Recommend confirmation, undo, inline validation, appropriate
disabled states, clear destructive styling, progress feedback. Do not
recommend unnecessary confirmation dialogs for trivial or reversible
actions.

### 10. Perceived Performance Audit (full; screenshots only)
A screenshot cannot prove actual performance. Evaluate visible indicators:
loading indicators; skeleton states; progress indicators; optimistic
feedback; empty states; button feedback; submission feedback; long-running
operation visibility. Identify designs that may make users feel the app is
slow, frozen, unresponsive, uncertain, or broken. Move real performance
checks to the Runtime Verification Checklist. Do not infer poor performance
from visual complexity alone.

Build budgets (measured by build-watch.ps1, enforced at build stage):
startup `ActivityManager: Displayed` ≤ 2000 ms (warn above, error above
3000 ms); heavy jank = Choreographer skip ≥ 20 frames (warn); all
clickable views ≥ 48 dp (error); no FATAL EXCEPTION / ANR (error). Carry
build-watch warnings/errors into the Issue Register at severity ≥ 4.

### 11. Dark Mode Review (full; when dark-mode screenshots available)
Text readability; surface hierarchy; contrast; elevation perception; icon
visibility; disabled states; error states; color meaning; brand
consistency. When only light mode is available, identify dark-mode risks
for verification without claiming confirmed defects.

### 12. Tablet and Foldable Review (full; for large/landscape layouts)
Excessive unused space; overstretched content; appropriate content width;
multi-pane opportunities; navigation adaptation; orientation resilience;
fold/hinge-aware layout risks. Do not assume a phone layout works on large
screens.

### 13. Design System and DaisyUI Consistency (full)
Review consistency across buttons, inputs, cards, alerts, modals,
navigation, spacing, border radius, typography, colors, interaction states.
For B4XDaisy apps, check whether visually similar components stay consistent
across screens. Do not force web-specific conventions onto native Android
UX when they conflict with mobile usability.
Also compare the rendered screen with its approved Visual Direction: is its
product-specific character visible, does its hero moment serve the task, and
do its expressive choices remain clear and accessible? Consistency supports
the chosen design route; it does not mean every app or every screen must look
the same.

### 14. Conversion and Task Completion (full; when a measurable goal exists)
For registration, login, checkout, payment, booking, data capture,
onboarding: CTA visibility and clarity; decision friction; trust
indicators; required effort; abandonment risk; completion confidence. Focus
on task success rather than aggressive conversion tactics.

## Severity and Priority Model

| Severity | Meaning |
|---|---|
| 1/5 | Cosmetic, negligible usability impact |
| 2/5 | Minor, occasional friction |
| 3/5 | Moderate, affects clarity, efficiency, or confidence |
| 4/5 | Serious, likely frustration, mistakes, or abandonment |
| 5/5 | Critical, may prevent task completion or exclude users |

Ship blocker: any finding at severity 4 or 5.

Also assign **Priority: Now / Next / Later**, determined by severity,
frequency, user impact, implementation effort, and expected ROI. A Severity
3 issue may be Priority Now if it affects a common workflow.

## Output Format

### Executive Summary (full mode)

Provide **Overall Audit Score**, **UI Score**, **UX Score**, **Accessibility
Score**, **Mobile Interaction Score**, and **Perceived Performance Score**
(each /100). State these are structured expert-review estimates based on
supplied evidence, not scientifically validated measurements.

### Issue Register

One block per issue:

```
### Issue #N — Short Title

**Category:** UI / UX / Accessibility / Navigation / Forms / Error Prevention / Mobile Interaction / Performance Perception / IA / Conversion / Design System
**Severity:** X/5
**Priority:** Now / Next / Later
**Confidence:** High / Medium / Low
**Verification Required:** Yes / No
**Rule:** <Nielsen #X | Material #Y | WCAG 2.2 AA | RULE-XXX>   (B4X overlay)

**Problem:**
Describe the issue clearly.

**Evidence:**
State what in the screenshot supports the finding.

**Why It Matters:**
Explain the likely user impact.

**Recommendation:**
Specific, practical improvement.

**Expected Impact:**
Describe what should improve after the fix.

**Screenshot Location:**
File: <AppFolder>/ux-review/screens/<file>.png   (must exist; B4X overlay)
Area: <e.g. top app bar / bottom-right CTA / form field group>
```

### Summary Sections (after the issue register)

- **Top 5 Improvements** (quick) / **Top 10 Improvements** (full) — ranked by impact and priority.
- **High-ROI Quick Wins** — strong benefit, low effort.
- **Accessibility Blockers** — confirmed or strongly suspected, separately.
- **Runtime Verification Checklist** (full) — items screenshots cannot prove: actual touch-target dimensions, contrast-ratio measurement, TalkBack labels, focus order, dynamic font scaling, keyboard behavior, loading behavior, animation smoothness, startup performance, scroll performance. Before filling this in, read `<AppFolder>/ux-review/BUILD-WATCH-<YYYYMMDD>.md` if it exists (auto-generated by `build-watch.ps1` during `install.ps1`). It evidences crash-free launch, touch-target dp, TalkBack label presence, startup time, and frame jank at build stage. Mark those as **Verified at build** here, not Verification Required; carry its warnings/errors into the Issue Register. Items it does not cover (contrast ratio, focus order, dynamic font, keyboard, loading, scroll) stay Verification Required: Yes unless you measure them.

For forms that use `B4XDaisyInput`, report these runtime checks separately:

- **IME action flow:** each soft-keyboard action advances to its explicit next
  control or performs the documented final action; multiline Enter remains
  newline unless the contract says otherwise.
- **Hardware keyboard order:** Tab and Shift+Tab traversal, when in scope,
  checked separately from IME action handling.
- **IME viewport:** fields near the top, middle, and bottom remain visible
  after resize; partial native auto-scroll does not cause jumps; closing the
  keyboard restores the expected scroll viewport.
- **TalkBack focus:** checked independently for labels, visible focus, and
  unintended submission/dismissal.

Mark each item Verification Required unless runtime evidence exists. A build
watch or screenshot does not prove keyboard traversal or IME behavior.
The release gate reads `<AppFolder>/ux-review/IME-VERIFICATION.json`; run
`verify-ime-forms.ps1 -Phase Runtime` after recording results. Do not mark
release readiness complete while any in-scope form check is `NOT_RUN` or
`FAIL`.
- **Performance Perception Risks** (full) — visible UX patterns that may make the app feel slow.
- **Strengths** — effective decisions to preserve.
- **Design Consistency Risks** (full) — patterns likely to become inconsistent as the app grows.

## Multi-Screen Flow Review (when multiple screenshots supplied)

1. Review each screen individually. 2. Identify each screen's purpose.
3. Trace the intended user journey. 4. Evaluate transition clarity.
5. Evaluate navigation consistency. 6. Identify repeated effort.
7. Identify friction and abandonment points. 8. Identify missing feedback.
9. Evaluate error recovery. 10. Evaluate confidence and completion
efficiency.

Then provide a **Flow Assessment**: primary user goal; estimated friction
level (Low/Medium/High); most vulnerable step; likely abandonment point;
best opportunity for simplification; recommended flow changes.

## Screen-by-Screen Review Mode (when many screenshots supplied)

Structure as `## Screen N — [name or inferred purpose]` with Strengths,
Issues, Recommendations per screen, then the cross-screen Flow Assessment.
Record recurring design-system issues once and list affected screens; do
not duplicate the same systemic issue per screen.

## Android Context and B4X/B4A Implementation Context

Assume Android unless stated otherwise. Prefer Android conventions over
iOS. For B4X/B4A: focus on achievable implementation recommendations;
consider density-independent sizing and device variation, keyboard behavior
and inset handling, edge-to-edge layouts and safe areas, orientation and
screen-size variation. Do not assume Jetpack Compose, React Native, or
Flutter. Describe the UX/UI change first; include implementation details
only when requested (the B4X fix-ticket overlay below is the explicit
request for implementation detail in this project).

## Reviewer Behavior

Be direct, specific, evidence-based, constructive, practical,
platform-aware. Avoid "Looks good", "Could be improved", "Nice design",
"Make it more modern". For every finding explain: what is happening, where
it occurs, why it matters, what should change, what impact the change
should have. **Do not invent problems to make the review appear thorough.
Do not confuse personal visual preference with a usability defect.** If
the screen is strong in an area, explicitly identify that strength.

## Final Assessment (end every audit)

- **Release Readiness:** Ready / Ready with Minor Fixes / Needs UX Work / Significant Redesign Recommended
- **Highest-Priority Problem**
- **Highest-ROI Improvement**
- **Most Important Accessibility Concern**
- **Most Important Runtime Verification**
- **Recommended Next Step**

Give the developer a clear decision about what to fix first.

## Core Principle

The purpose is not to generate the longest possible list of criticisms. It
is to identify the issues that most materially affect user success, clarity,
accessibility, efficiency, confidence, and perceived quality. Prioritize
meaningful findings over superficial observations.

---

## B4X-Specific Overlays

The generic spec above applies to any Android app. These overlays adapt it
to a generated B4XDaisyUIKit app whose `.bas` source sits beside the
screenshots.

1. **Cite the rule.** Every Problem statement ends with the rule ID or
   heuristic it violates (the **Rule:** field). The quantitative doctrine
   (Fitts >= 48dp, Hick <= 5 nav items, Miller 3-5 field chunking, 4-state
   UI completeness, WCAG 2.2 AA contrast >= 4.5:1) lives in
   `../b4xdaisyuikit/references/ux-master-doctrine.md` and
   `../b4xdaisyuikit/references/design-heuristics.md`. Read them and cite by
   ID (e.g. `RULE-LAYOUT-003`). No rule, no finding.

2. **Screenshot must exist on disk.** `Screenshot Location` must include a
   real PNG path in `<AppFolder>/ux-review/screens/`, plus the area within
   the screen. If no screenshot covers the issue, do not file it. One
   screenshot per issue block; an issue spanning two screens is two issues.

3. **No source-only findings.** If you cannot see it on the screenshot, it
   is not a visual issue. Code-level problems belong in the static
   `verify-conformance.ps1` gate, not here.

4. **Fix tickets are drafts, never applied.** Every finding carries a
   drafted B4X fix ticket appended after the Recommendation/Expected Impact:
   file, sub, approximate line, the property to set, and a 3-8 line
   paste-ready snippet. App-authored page `.bas` files are user-locked pre-release (orchestrator/human unlock flow); `B4A/B4XDaisy*.bas` library source is immutable and never edited. The user
   unlocks the flagged file, applies, re-locks.
   Do not apply fixes yourself. (This is the explicit project-level request
   for implementation detail that §15 of the generic spec makes optional.)

   ```
   **Fix Ticket** (drafted, NOT applied):
        File: <PageName>.bas  (user-locked pre-release — needs orchestrator/human unlock)
       Location: <sub name> / approx line
       Change: <concrete B4X property set or layout delta>
       <preformatted B4X snippet, 3-8 lines, ready to paste>
   ```

5. **No invented component APIs in tickets.** Every property in a fix
   ticket must come from
   `../b4xdaisyuikit/references/component-manifest.md` or
   `../b4xdaisyuikit/components/<name>.md`. If unsure a property exists, say
   so in the ticket and leave a comment instead of code. This mirrors the
   confidence rules: a B4X property you cannot verify is a
   `Verification Required: Yes` item, not a confident code change.

6. **Cap severity at 5.** No dramatics. A 5 means task completion is blocked
   or user data is at risk, nothing less.

7. **Review against the approved visual direction and design quality bar.** Read the screen contract's
   `Visual Direction` and `Visual Review Criteria`, plus `../b4xdaisyuikit/references/anti-slop.md` (apply the 3-finding material cap, `distill` Design Debt Audit, and **grayscale-first hierarchy dominance check**) and `../b4xdaisyuikit/references/design-quality-playbook.md` §5 (score the 6 dimensions 0–4: min 3, avg >= 3.5, primary/home screen 4 on Distinctiveness & Hero Moment). Verify concentric `dip` radii (`R_outer = R_inner + P`), optical icon alignment, and vertical headroom for larger system font scales (`1.5x–2.0x`) so text wraps cleanly without clipping `AutoFit` cards. Compare the rendered
   screenshot with its stated hierarchy, density, visual character, and
   guardrails. Report concrete, observable departures with screenshot evidence;
   do not turn personal taste into a defect. An approved direction never
   overrides accessibility, Android conventions, product requirements, or
   verified B4XDaisyUIKit constraints. If the contract has no direction, assess
   consistency with the existing app and report that basis.

## Report

Write the report to `<AppFolder>/ux-review/UX-REVIEW-<YYYYMMDD>.md` using the
Output Format above (Executive Summary in full mode, Issue Register, Summary
Sections, Flow Assessment if multiple screens, Final Assessment), then the
sign-off checklist:

```
## Sign-off
- [ ] All severity 4-5 findings fixed and re-verified on device
- [ ] No invented component APIs in fix tickets
- [ ] Re-ran static gate (verify-conformance.ps1) after fixes
- [ ] Full gate sweep re-run after fixes (not just the failed check)
```

End the report with the verdict block (one line each, every line names the tool run or file read):

```text
Swept: <commit> / Sweep: <check + output per gate> / Goals: <acceptance test → satisfied/not satisfied + evidence>
/ Fixed: <what + re-sweep result> / Open: <warns/nits w/ severity> / Unseen: <what could not be observed + why>
/ Verdict: READY | NOT READY
```

Rules: unmeasured = not satisfied. No "ready with caveats" — a caveat is a warn or a blocker, name it.

## Loop

1. Build + install: `./install.ps1`.
2. Capture: `pwsh -File <skill>/references/capture-screens.ps1 -AppFolder <app>`.
   Navigate to each page and re-run with `-Label <PageName>`. Verify source-to-screenshot freshness with `-VerifyReceipt` (`ux-review/visual-evidence.json` SHA-256 receipt).
3. Review: run this pass over the PNGs in `ux-review/screens/` in a fresh subagent/critic context when possible (do not grade your own render blindly). Check interactive state transitions too (error recovery clearing stale markers, double-tap guards, chart taps, and motion/animation frames rather than stills alone). State the mode (`quick` or `full`).
4. Apply: user unlocks the flagged `.bas`, pastes the drafted fix ticket,
   re-locks. Do not apply fixes yourself.
5. Re-verify: re-run static gate + re-capture + re-review (keeping the best candidate across the cap-3 loop, not blindly the last) until no severity >= 4 remains.

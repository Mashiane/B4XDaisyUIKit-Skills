---
name: design-intelligence
description: Framework-agnostic design-decision doctrine for AI agents building UI — the "decide WHAT the UI should be" layer shared with SithasoDaisy5-Skills. Cite DI-* sections in your reasoning trace.
---

# Design Intelligence — the decision layer

Component skills answer "how do I build X". This doctrine answers "should X exist, and what should it be". **Generation quality is decided before the first component is emitted.**

Every section below is framework-agnostic across `SithasoDaisy5-Skills` (web) and `B4XDaisyUIKit-Skills` (native Android). Platform mapping happens in the consuming suite's own references.

---

## DI-1 · The decision pipeline

```text
USER / BUSINESS PROBLEM
    ↓
USER JOURNEY        — who does what, in what order, why
    ↓
TASK / INTENT       — the actual job on this screen
    ↓
INFORMATION ARCHITECTURE — what content exists, how it groups
    ↓
SCREEN CONTRACT     — formalized (screen-contract.template.md)
    ↓
VISUAL DESIGN SYSTEM — theme, tokens, hierarchy
    ↓
LAYOUT → COMPONENTS → IMPLEMENTATION
    ↓
VISUAL + UX VALIDATION
```

Rule: an agent that cannot state the **primary task** of a screen in one sentence is not ready to generate that screen. Fill the screen contract first.

## DI-2 · Visual hierarchy

Hierarchy is expressed through size, weight, color, and space:

| Rank | Instrument | Native expression |
|---|---|---|
| 1 — Primary task | size + color | Hero numeric / `primary` `B4XDaisyButton`, one per screen |
| 2 — Key data | size | Large values, medium labels (`B4XDaisyText` headings) |
| 3 — Supporting data | weight | Semibold labels, regular values |
| 4 — Metadata | space + muted tone | Small captions, pushed to card edges |

Anti-rules: two elements cannot share rank 1. Spacing ranks content as strongly as styling does.

## DI-3 · Information & task hierarchy

- **Primary task**: the reason the screen exists. Visually dominant, reachable in one interaction.
- **Secondary tasks**: support the primary. Grouped, visually subordinated.
- **Tertiary/rare tasks**: behind overflow menus, `B4XDaisyDrawer`, or settings.
- Group related content by proximity first, whitespace second, dividers (`B4XDaisyDivider`) third, and `B4XDaisyCard` only when grouping a distinct domain object.

## DI-4 · Progressive disclosure

Show the 20% that serves the primary task; make the rest discoverable, not stacked:
- Detail behind `B4XDaisyCollapse` / `B4XDaisyAccordion`, `B4XDaisySheetModal`, or a detail page.
- Progressive multi-step flows when a task exceeds 7 inputs (Miller).
- Defaults over configuration: prefill the common choice.

## DI-5 · Cognitive load

- **Recognition over recall**: show options; don't force users to memorize paths.
- ≤ 5 simultaneous choices at any decision point (`B4XDaisyDock` / `B4XDaisyTab` — Hick's Law).
- ≤ 7 controls per form group (Miller), grouped logically.
- Consistency is load reduction (Jakob): same semantic → same component → same position.

## DI-6 · Content density

| Density | When | Character |
|---|---|---|
| Hero | onboarding, welcome, single-focus screens | one message, generous vertical spacing |
| Comfortable | consumer apps, dashboards | cards, breathing room (`16dip` padding) |
| High | inventory, POS, admin lists | compact rows (`B4XDaisyList`), less chrome |

Pick density per screen in the screen contract.

## DI-7 · Visual rhythm

- Use consistent `dip` spacing steps (`pageScroll.PagePadding`, `pageScroll.YGap`, `8dip` / `16dip` / `24dip`).
- Align to `pageScroll.UsableWidth`; ragged horizontal edges read as layout defects.
- Repeat identical internal layouts across sibling cards.

## DI-8 · Scanning patterns

- Text-heavy reading surfaces: **F-pattern** — front-load meaning in headings and leading row labels.
- Dashboards and lists: **layer-cake scanning** — consistent row/card geometry lets users scan fast.
- Place primary submit/CTA actions where the scan finishes (bottom of card or form).

## DI-9 · Mobile ergonomics (touch)

- **Thumb zone**: primary and frequent navigation lives in the bottom `B4XDaisyDock` or lower third; destructive/rare actions sit away from accidental taps.
- Touch targets MUST meet `>= 48dip` (`44dip` absolute floor, Fitts's Law / WCAG 2.5.5).
- Gesture affordances (`B4XDaisySheetModal` swipe, `B4XDaisyDrawer`) must have visible button equivalents.

## DI-10 · Platform & context conventions

- **Design intent ≠ platform convention ≠ implementation.** Never import web DOM/CSS layouts onto Android.
- Android native: hardware/gesture Back navigation, IME keyboard actions + resize (`verify-ime-forms.ps1`), TalkBack labels, and density-independent `dip` scaling are first-class.
- Respect `B4XDaisyPageScroll` + `AutoFit` vertical accumulator math (`RULE-LAYOUT-003`).

## DI-11 · The 2-second test (screen-level acceptance)

Answer in the screen contract before coding, and re-verify on the captured device PNG:
1. What is the primary task? (one sentence)
2. What element dominates the visual hierarchy? (one element)
3. What is the obvious next action? (one action)
4. What must the user recognize, not recall?

## DI-12 · Anti-cargo-cult clause

Never map mockup pixels 1:1 to components. Extract **function first, structure second, style last**:
- "There is a card" → grouped visual region → choose `B4XDaisyCard`, `B4XDaisyDivision`, `B4XDaisyList`, or plain spacing.
- "There is a button" → an action → choose `B4XDaisyButton`, `B4XDaisyIconButton`, `B4XDaisyMenu`, or `B4XDaisyText`.

## DI-13 · Tesler's Law (Conservation of Complexity)

Every screen carries irreducible complexity—either the **application** absorbs it (smart defaults, prefilled values, inferred navigation, single-tap retry) or the **user** pays it in inputs, dialogs, and friction. Simplify user-facing fields by pushing complexity into system defaults cleanly.

## DI-14 · Concentric Geometry, Optical Alignment & Tabular Numerals

1. **Concentric Radii**: Nested surfaces follow `OuterRadius = InnerRadius + Padding`. Do not mix disconnected `Rounded` values inside padded cards without a deliberate scale rule.
2. **Optical over Geometric**: Asymmetric icons (play triangles, directional chevrons, circular badge offsets) require subtle `+1–2dip` optical adjustment where mathematical centering looks skewed.
3. **Tabular Numerals**: Counters, currency rows, stock quantities, and countdowns require fixed-width numerals so live updates scan vertically and never jitter horizontally.
4. **De-Cardification**: Prefer whitespace -> tonal contrast -> divider -> card (`DI-3`). Do not wrap lists or tables in redundant outer card borders.

---

## Relationship to other doctrine

| File | Scope |
|---|---|
| `ux-master-doctrine.md` | Quantitative laws (Fitts/Hick/Miller/WCAG) + Definition of Done |
| `creative-director.md` | Theme/density/palette decisions for a project |
| `design-archetypes.md` | Curated native archetypes, concentric geometry, and 5-part Design Rationale |
| `state-recipes.md` | Native 4-state UI recipes (Loading, Populated, Empty, Error) |
| `navigation-and-state.md` | B4XPages stack, drawers/sheets, Back key, state lifetime |
| `rules-enforcer.md` | Mechanical rules enforced by `b4x-verify` |

Cite `DI-*` IDs in the reasoning trace whenever a design decision is non-obvious.

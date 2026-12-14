---
name: design-archetypes
description: Curated native Android UI archetypes, concentric dip radius scaling, and lightweight Design Rationale format for B4XDaisyUIKit. Prevents default card-stack slop by pairing product intent with B4XDaisyVariants themes and explicit exclusions.
---

# Design Archetypes & Micro-Decision Rationale — Native Android Edition

Defaulting every B4A screen to identical stacked rounded cards is **Single-Archetype AI Slop**. For a greenfield app or major redesign, pick **one** archetype below and record it in the screen contract's `Visual Direction`.

---

## 1. Six Curated Native Android Archetypes

| Archetype | Best For | Surface & Border Formula | Typography & Numerals | Explicit Exclusions (Ban) |
|---|---|---|---|---|
| **1. Clinical / Compliance Crisp** | Healthcare, inspections, HR, audit forms | Flat `base-100` surface, hairline `1dip` subtle border, `Shadow = "none"`, `rounded-lg` cards / `rounded-md` inputs | Clear `20dip` headings, generous `12dip–16dip` input spacing, tabular figures on IDs/dates | No multi-layer elevation blur hacks, no playful bounce animations |
| **2. Financial / Telemetry Tabular** | Inventory ledgers, metering, live ops | High-density list rows separated by spacing/dividers before card boxes | Tabular numeral alignment across currency, stock counts, deltas | `0ms` transition on frequent list updates/tab switches; no card wrapping every row |
| **3. Consumer Editorial** | Media, learning, catalog discovery | Generous vertical breathing room (`20dip–24dip` section gaps), typography-led hierarchy | High contrast heading-to-body jump (`24dip` -> `14dip`), muted captions | Avoid repeating 4 equal square stat widgets at top of every screen |
| **4. Industrial / Field High-Contrast** | Warehouse, stock-take, outdoor POS | Solid high-contrast `base-100`/`neutral` surfaces, `>= 48dip` touch targets, `12dip` minimum separation | Bold short labels, clear semantic status pills | No low-contrast alpha translucency over busy backgrounds |
| **5. Warm Retail / Hospitality** | Booking, ordering, member portals | Concentric soft corners (`Card = rounded-2xl`, `Padding = 12dip`, `Inner = rounded-lg`), warm accent | Clean scannable prices and single bottom thumb-zone CTA | Strictly **1 primary CTA** per viewport |
| **6. Focused Utility / Scanner** | Quick lookup, settings, barcode tools | Clean minimal surface, bottom-sheet quick actions, neutral backdrop | Monospace reserved strictly for SKUs/codes; proportional UI type elsewhere | Zero idle animations blocking instant scan/search workflows |

---

## 2. Concentric Radius Formula (`R_outer = R_inner + Padding`)

When nesting an image, inner panel, or action row inside a padded container (`Padding = P` in `dip`), keep corner radii concentric (`R_outer = R_inner + P`) and lock the screen to a single coherent radius scale (`[FINISH-RADIUS]` allows `<= 2` non-theme radius tokens).

---

## 3. Lightweight Design Rationale Log (5-Part)

When a screen deviates from its archetype or default vertical flow, record this compact rationale in the screen contract:

```text
Decision: <chosen layout, radius, or motion deviation>
Context: <user workflow or device constraint forcing the choice>
Options: <2 alternatives considered and rejected>
Trade-off: <what simplicity/flexibility is traded>
Validation: <device capture PNG + G6 inspection check>
```

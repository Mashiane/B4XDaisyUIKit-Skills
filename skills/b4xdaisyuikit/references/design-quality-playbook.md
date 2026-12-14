---
name: design-quality-playbook
description: Practical art direction and rendered-screen quality bar for creating distinctive, usable B4XDaisyUIKit native Android apps. Use before implementation for new screens and during visual critique.
---

# Design Quality Playbook — Native Mobile Edition

This playbook establishes the art direction standards and rendered visual quality bar for native B4A applications built with B4XDaisyUIKit. It serves as the bridge between functional UX planning and a native mobile application that feels deliberately designed, ergonomically sound, and visually polished.

---

## 1. Why the Gate Exists

Compilation success (`B4ABuilder exit 0`), zero pre-scan errors, and component coverage do **not** guarantee mobile visual quality. A screen can compile cleanly and still:
- Look like an unstyled developer debug form.
- Force tiny $24\text{dp}$ touch targets that frustrate mobile users.
- Crowd 8 items into a bottom bar, causing thumb collisions.
- Clip content below the bottom navigation bar due to missing scroll insets.
- Misalign icons and labels across repeated card rows.

Treat the rendered mobile screen on device/emulator as the true product; source code alone is not visual evidence.

---

## 2. Set Art Direction: The Mobile Creative Brief

For every new application, and for any screen undergoing major visual changes, establish a concise **Mobile Creative Brief** before generating code:

```text
Product & Audience:
Primary Mobile Job:
Three visual routes: Distinct concepts grounded in this product, not three palette swaps. Give each a short name, mood, composition or surface idea, and signature interaction or detail. Select the strongest route and record why it fits the job and audience.
Visual Thesis: One sentence describing the intended feeling and the reason this interface should feel different from a generic app in its category.
Character: Three concrete adjectives, plus one visual device that makes them visible (for example, editorial type hierarchy, a warm illustrated canvas, or crisp data-led composition).
Hero Moment: The most memorable first-viewport moment or interaction. It must express the product's value or make a meaningful task satisfying, not add decoration for its own sake.
Composition: Name the focal point, supporting regions, and one deliberate contrast in scale, color, shape, density, imagery, or surface.
Thumb-Zone Layout: Place frequent actions for comfortable reach while preserving the intended composition.
Density: Choose based on task and content. Do not apply one spacing recipe to every screen.
Color Roles: Map semantic roles to supported theme values. Multiple coordinated hues are allowed when the product direction needs them; keep action hierarchy and text contrast clear.
Imagery & Iconography: Choose a coherent visual language and use real, product-relevant assets where they improve recognition or emotion. Do not leave generic placeholders in a finished screen.
Motion & Feedback: State what motion communicates (cause/effect, focus, orientation, or continuity), name any signature interaction, and ensure essential meaning is still clear without motion.
Explicit Exclusions: Name category clichés or effects that would undermine this particular direction, rather than banning expressive treatments across all apps.
```

For app-level design, generate and compare the three routes before component selection. For a bounded screen change, inherit the approved route and create alternatives only when the user asks for a redesign or the current direction conflicts with the task. A signature detail can be expressive, but keep it focused: one hero moment with supporting details, not a collection of competing effects.

---

## 3. Translate Direction into a Native Token System

Select design tokens once and apply them systematically across all B4XPages:

### Typography Hierarchy
Native Android screens require distinct typographic scale steps:
- **Screen Title**: $20\text{dip} - 24\text{dip}$, Bold.
- **Section Heading**: $16\text{dip} - 18\text{dip}$, Semi-Bold.
- **Body Text**: $14\text{dip} - 15\text{dip}$, Regular (`base-content`).
- **Secondary / Hint Text**: $12\text{dip} - 13\text{dip}$, Muted (`base-content` with alpha or neutral).
- **Stat / KPI Value**: $24\text{dip} - 32\text{dip}$, Bold.

### Surface, Color & Contrast
- **Page Canvas (`base-100`)**: The foundational background for all screens.
- **Surfaces**: Use supported surface roles to create hierarchy. Not every group needs a card; use open space, dividers, imagery, or tonal contrast when they fit the visual direction.
- **Semantic Colors**: Keep meanings consistent and maintain clear action hierarchy. A direction may use multiple coordinated hues, gradients, illustration, or strong tonal fields when supported by available APIs and assets.
- **Contrast Ratios**: Strictly adhere to WCAG 2.2 AA ($\ge 4.5:1$ for body copy, $\ge 3:1$ for large headings).

### Mobile Spacing Rhythm
- **Outer Page Padding**: Standard $16\text{dip}$ ($12\text{dip}$ on compact screens).
- **Control Gaps**: Standard $8\text{dip}$ between form inputs, $12\text{dip} - 16\text{dip}$ between sections.
- **Vertical Navigation Insets**: Reserve $56\text{dip}$ top inset for `B4XDaisyNavbar` and $64\text{dip}$ bottom inset for `B4XDaisyDock`.
- **Chart-to-Legend Proximity**: Keep circular/radial/pie chart outer arcs close to their bottom legend ("just big enough", roughly $8\text{dip} - 16\text{dip}$ gap, balanced with top subtitle spacing and card bottom padding). Flag $\ge 24\text{dip}$ floating gaps in post-build screenshots (`SelectionShift = 0`, `MinOffset = 0`, `LegendDrawInside = True` with compact `ExtraBottomOffset`, and trim excess card height).

---

## 4. Mobile Composition Rules

1. **Thumb-Zone Prioritization**: Position frequent, high-value actions in the bottom half of the screen where thumbs rest naturally. Avoid putting primary actions solely at the top right of the screen.
2. **One Primary Action per Viewport**: Never present multiple competing primary buttons on screen. Use `setVariant("primary")` for the key path; subordinate actions must use `secondary`, `neutral`, `soft`, or `ghost` style.
3. **Consistent Vertical Accumulator**: Always calculate `y = y + comp.GetComputedHeight + gap` to ensure dynamic text, translated strings, and larger accessibility fonts never cause layout overlap.
4. **Reachable State Completeness**: Every asynchronous or data-bound screen must support the states it can actually reach:
   - **Loading**: `B4XDaisyLoading` spinner or `B4XDaisyDivision` skeleton cards.
   - **Populated**: Formatted cards, metric stats, or item lists.
   - **Empty**: Informative graphic/icon + explanatory message + CTA to add data.
   - **Error**: Clear error message + retry action button.
5. **Purposeful Motion & Frequency Economics**: Use motion only when it clarifies cause/effect, focus, continuity, or hero character. Actions triggered frequently (`B4XDaisyDock` tab switches, search filtering, keyboard/IME submit) MUST use `0ms` transition—never delay repeat flows. Keep press feedback `<= 160ms`, `B4XDaisyVariants.ShiftSiblingsBelow` / dialog/sheet transitions `<= 250ms` with smooth decelerating (`ease-out`) settle, avoid `scale(0)` pops, and respect system reduced-motion settings cleanly.
6. **Concentric Geometry, Optical Balance, Tabular Numbers & Bitmaps**: Follow `OuterRadius = InnerRadius + Padding` (`design-archetypes.md`), align numeric columns with fixed-width numerals without forcing monospace onto headings, apply `+1–2dip` optical nudges on asymmetric icons inside circles, and decode raster images via `LoadBitmapResize` matching view `dip` bounds so scrolling stays junk-free (`OOM`-safe).

---

## 5. Render, Inspect, and Score (The G6 Visual Quality Gate)

Evaluate rendered device/emulator screenshots against these six dimensions (scored 0 to 4):

| Dimension | 0–1: Fail | 2: Weak | 3: Solid | 4: Exceptional |
| :--- | :--- | :--- | :--- | :--- |
| **1. Task Clarity & Hierarchy** | Primary action or purpose is ambiguous. | Competing focal points; unclear visual weight. | Clear primary action; easily scannable layout. | Instant comprehension; effortless visual pathway. |
| **2. System Coherence & Tokens** | Inconsistent colors, fonts, or spacing obscure meaning. | Mostly default styles; tokens applied mechanically. | Semantic roles and type/spacing choices support the selected direction. | A coherent visual system with a memorable, product-specific character. |
| **3. Mobile Ergonomics & Touch** | Touch targets $< 44\text{dip}$; buttons clip screen edge. | Reaching targets requires hand shifting; cramped inputs. | All touch targets $\ge 48\text{dip}$; comfortable spacing. | Optimized thumb-zone placement and touch handling. |
| **4. Layout & Content Craft** | Overlapping views; unscrollable clipped content. | Awkward white space; uneven vertical gaps. | Consistent vertical accumulator math; proper `AutoFit`. | Flawless vertical flow adapting to variable content. |
| **5. Finish & State Completeness** | Reachable states missing; broken or placeholder assets. | Generic states or feedback that leaves users unsure. | Reachable states have clear feedback and recovery. | Details, transitions, and states feel intentionally finished. |
| **6. Distinctiveness & Hero Moment** | Generic template; no recognizable visual idea. | A stated direction is barely visible in the rendered screen. | Product-specific visual character is clear and supports the task. | A memorable first-view or interaction expresses the product's value without harming usability. |

### Release Quality Threshold
- **Minimum score**: No single dimension below **3**.
- **Average score**: At least **3.5** across all six dimensions.
- **New app signature**: The primary/home screen must score **4** on Distinctiveness & Hero Moment. Supporting utility screens may score 3 when they clearly inherit the app's chosen visual route and the extra expression would compete with their task.
- **Hard blockers**: Any clipped view, missing icon, crash on rotation, touch target $< 44\text{dip}$, or unhandled error state is an automatic **FAIL**.

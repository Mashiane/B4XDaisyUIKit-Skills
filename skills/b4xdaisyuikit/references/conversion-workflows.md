# B4XDaisyUIKit — Universal Conversion Engine (HTML, Screenshots & Figma)

> **The comprehensive transformation protocol for converting Web DaisyUI / Tailwind HTML markup, UI screenshots/mockups, and Figma auto-layouts into 100% native B4X view hierarchies.**

---

## 🌐 1. Web DaisyUI / Tailwind HTML $\rightarrow$ Native B4X Conversion

When given web HTML markup, JSX, or Tailwind CSS templates, follow this deterministic translation protocol:

### Step-by-Step HTML Translation Protocol

1. **Strip All Web/DOM Artifacts**:
   * Eliminate all `<div class="...">`, `<span...>`, `<header>`, `<footer>`, `<style>`, and inline JavaScript event listeners (`onclick=...`).
   * Never output `WebView`, CSS stylesheets, HTML string templates, or Tailwind class strings. Every element must become a native B4X custom view.

2. **Complete Official DaisyUI 5 Component Coverage Alignment**:
   Map official DaisyUI 5 web components directly into the native B4XDaisyUIKit component framework:

   | Official DaisyUI Category | Official DaisyUI Web Element / Class | Native B4XDaisyUIKit Class | Key Native Method / Property |
   | :--- | :--- | :--- | :--- |
   | **Actions** | `.btn` | `B4XDaisyButton` | `Variant`, `Style`, `Size`, `IconName` |
   | | `.btn-circle` / `.btn-square` | `B4XDaisyIconButton` | `Shape`, `IconAsset`, `Size` |
   | | `.dropdown` | `B4XDaisyDropdown` | `Items`, `SelectedValue`, `Open` |
   | | `.modal` | `B4XDaisyModal` / `B4XDaisySheetModal` | `Show`, `Dismiss`, `ConfirmText` |
   | | `.swap` | `B4XDaisySwap` | `SwapType`, `ActiveState`, `Rotate` |
   | | `.theme-controller` | `B4XDaisyVariants` / `B4XDaisyApp` | `SetTheme`, `SwitchTheme` |
   | **Data Display** | `.accordion` | `B4XDaisyAccordion` | `OpenOnlyOne`, `AddItemBasic`, `Refresh` |
   | | `.alert` | `B4XDaisyAlert` | `Title`, `Text`, `Variant`, `Style` |
   | | `.avatar` / `.avatar-group` | `B4XDaisyAvatar` / `B4XDaisyAvatarGroup` | `Image`, `Mask`, `ShowOnline`, `AddAvatar` |
   | | `.badge` / `.filter` | `B4XDaisyBadge` / `B4XDaisyBadgeGroupSelect`| `Text`, `Variant`, `Style`, `ItemsSpec` |
   | | `.card` | `B4XDaisyCard` / `B4XDaisyInfoCard` | `Title`, `Style`, `Shadow`, `LayoutMode` |
   | | `.carousel` / `.carousel-item`| `B4XDaisyCarousel` / `B4XDaisyCarouselItem`| `AutoPlay`, `Interval`, `AddImageSlide` |
   | | `.chat` | `B4XDaisyChat` | `AddMessage`, `Variant`, `Placement` |
   | | `.collapse` | `B4XDaisyCollapse` | `TitleText`, `Icon`, `Opened`, `Toggle` |
   | | `.countdown` | `B4XDaisyCountdown` | `TargetDate`, `TimeLeft`, `Start` |
   | | `.diff` | `B4XDaisyDiff` | `Image1`, `Image2`, `SplitPosition` |
   | | `.kbd` | `B4XDaisyKbd` | `Text`, `Size`, `Variant` |
   | | `.stat` / `.stats` | `B4XDaisyStat` / `B4XDaisyDashboard` | `Orientation`, `AddItem`, `Refresh`, `AddKpi` |
   | | `.table` / `.list` | `B4XDaisyList` / `B4XDaisyDashboard` | `AddItem`, `AddItemWithIcon`, `ItemClick` |
   | | `.timeline` | `B4XDaisyTimeline` | `AddItem`, `AddItemExplicit`, `Orientation` |
   | | `.text-rotate` | `B4XDaisyTextRotate` | `Items`, `Interval`, `Start` |
   | **Data Input** | `.input` / `input[type="text"]`| `B4XDaisyInput` | `Placeholder`, `LabelAbove`, `Text`, `Validate`|
   | | `.input[type="password"]` | `B4XDaisyInput` | `.Password = True`, `IconRight` |
   | | `.otp` / `pin` | `B4XDaisyOTP` | `Digits`, `Masked`, `AutoSubmit` |
   | | `.textarea` | `B4XDaisyInput (SingleLine = False)` | `MinLines`, `MaxLines`, `Placeholder`, `Text` |
   | | `.checkbox` / `.checkbox-group`| `B4XDaisyCheckbox` / `B4XDaisyCheckboxGroup`| `Checked`, `ItemsSpec`, `SelectedValues` |
   | | `.radio` / `.radio-group` | `B4XDaisyRadio` / `B4XDaisyRadioGroup` | `Checked`, `GroupName`, `ItemsSpec` |
   | | `.toggle` / `.toggle-group`| `B4XDaisyToggle` / `B4XDaisyToggleGroup` | `Checked`, `ItemsSpec`, `Orientation` |
   | | `.select` | `B4XDaisySelect` | `SetOptions`, `SelectedValue`, `Changed` |
   | | `.range` / `.dual-range` | `B4XDaisyRange` / `B4XDaisyDualRange` | `MinValue`, `MaxValue`, `Value` |
   | | `.rating` | `B4XDaisyRating` | `MaxValue`, `Value`, `Variant` |
   | | `.file-input` / `.file-handler`| `B4XDaisyFileInput` / `B4XDaisyFileHandler` | `ButtonText`, `FileName`, `PickImage` |
   | | `.color-picker` / `.color-wheel`| `B4XDaisyColorWheel` | `SelectedColor`, `Brightness` |
   | | `.signature` | `B4XDaisySignaturePad` | `SaveSignature`, `ClearSignature` |
   | | `.validator` | `B4XDaisyInput` / `B4XDaisyFieldset` | `Validate`, `ValidationRegex`, `ErrorText`|
   | **Layout** | `.divider` | `B4XDaisyDivider` | `Text`, `Direction`, `Variant` |
   | | `.drawer` (sidebar) | `B4XDaisyDrawer` | `Open`, `Close`, `Direction` |
   | | `.hero` | `B4XDaisyHero` | `BackgroundImage`, `OverlayVisible` |
   | | `.indicator` | `B4XDaisyIndicator` | `BadgeText`, `BadgeVariant`, `Placement` |
   | | `.join` (group) | `B4XDaisyRow` / contiguous layout | `Row.AddWithWeight(...)` or side-by-side `Y` math |
   | | `.mask` | `B4XDaisyAvatar` / `B4XDaisyImage` | `Mask` (`squircle`, `hexagon`, `heart`) |
   | | `.stack` | `B4XDaisyStack` | `AddView`, `StackDepth` |
   | | `.window` / `.mockup-browser` | `B4XDaisyWindow` | `Title`, `ShowControls`, `Url` |
   | | `.fieldset` | `B4XDaisyFieldset` | `Legend`, `GetContentPanel`, `AddContentView` |
   | **Navigation** | `.navbar` | `B4XDaisyNavbar` | `Title`, `BackVisible`, `AddButtonIconToEnd`|
   | | `.dock` / `.bottom-nav` | `B4XDaisyDock` | `AddItem`, `ActiveIndex`, `SetItemBadgeValue` |
   | | `.breadcrumbs` | `B4XDaisyBreadcrumbs` | `AddItem`, `SeparatorIcon`, `CrumbClick` |
   | | `.menu` / `.megamenu` | `B4XDaisyMenu` | `AddMenuItem`, `AddSubMenu`, `ActiveId` |
   | | `.pagination` | `B4XDaisyPagination` | `TotalPages`, `CurrentPage`, `PageChange` |
   | | `.steps` (wizard) | `B4XDaisySteps` | `AddStep`, `CurrentStep`, `Orientation` |
   | | `.tab` / `.segment` | `B4XDaisyTab` / `B4XDaisySegment` | `AddTab`, `ActiveIndex`, `TabClick` |
   | | `.link` | `B4XDaisyText` | `Link = True`, `Url`, `TextColorVariant` |
   | **Feedback** | `.alert` | `B4XDaisyAlert` / `B4XDaisySweetAlert` | `Title`, `Description`, `ConfirmDialog` |
   | | `.loading` / `.spinner` | `B4XDaisyLoading` / `B4XDaisyCanvasSpinner`| `LoadingType`, `Size`, `PrimaryColor` |
   | | `.progress` | `B4XDaisyProgress` | `Value`, `MaxValue`, `Color` |
   | | `.radial-progress` | `B4XDaisyRadialProgress` | `Value`, `Size`, `StrokeWidth` |
   | | `.skeleton` | `B4XDaisyDivision` (`IsSkeleton=True`) | `Rounded`, `BackgroundColor` |
   | | `.status` (dot) | `B4XDaisyStatus` | `StatusType`, `Ping`, `Pulse` |
   | | `.toast` | `B4XDaisyToast` | `ShowToast`, `Duration`, `Position` |
   | | `.tooltip` | `B4XDaisyTooltip` | `AttachTo`, `Placement`, `TooltipText` |
   | | `.aura` (glow) | `B4XDaisyAura` | `Wrap`, `Style`, `StartRotation` |
   | | `.hover-3d` | `B4XDaisyHover3d` | `Wrap`, `MaxTilt`, `Scale` |
   | | `.enjoy-hint` (tour) | `B4XDaisyEnjoyHint` | `AddStep`, `StartTour`, `NextStep` |
   | | `.shine-button` | `B4XDaisyShineButton` | `Shape`, `BurstCount`, `ActiveColor` |

3. **Map Form & Interactive Controls**:
   | Web HTML Control | Native B4X Component | Key Properties |
   | :--- | :--- | :--- |
   | `<input type="text" class="input">` | `B4XDaisyInput` | `.Placeholder`, `.LabelAbove`, `.Text` |
   | `<input type="password" class="input">` | `B4XDaisyInput` | `.Password = True`, `.LabelAbove = "Password"` |
   | `<textarea class="textarea">` | `B4XDaisyInput` | `.SingleLine = False`, `.MinLines = 3`, `.MaxLines = 5` |
   | `<button class="btn btn-primary">` | `B4XDaisyButton` | `.Variant = "primary"`, `.Text = "..."`, size in `AddToParent(..., 48dip)` |
   | `<button class="btn btn-outline">` | `B4XDaisyButton` | `.Style = "outline"`, `.Variant = "primary"` |
   | `<button class="btn btn-circle">` | `B4XDaisyIconButton` | `.Shape = "circle"`, `.IconName = "svg-name"` |
   | `<input type="checkbox" class="toggle">` | `B4XDaisyToggle` | `.Checked = True`, `.Variant = "primary"` |
   | `<input type="checkbox" class="checkbox">` | `B4XDaisyCheckbox` | `.Checked = False`, `.Variant = "secondary"` |
   | `<input type="radio" class="radio">` | `B4XDaisyRadio` | `.GroupName = "grp"`, `.Checked = True` |
   | `<select class="select">` | `B4XDaisySelect` | `.SetOptions(optionsList)`, `.SelectedValue = "..."` |
   | `<div class="badge badge-primary">` | `B4XDaisyBadge` | `.Variant = "primary"`, `.Text = "..."` |
   | `<div class="alert alert-warning">` | `B4XDaisyAlert` | `.Variant = "warning"`, `.Title = "..."`, `.Text = "..."` |
   | `<progress class="progress" value="70">`| `B4XDaisyProgress` | `.Value = 70`, `.Variant = "primary"` |
   | `<div class="radial-progress" ...>` | `B4XDaisyRadialProgress` | `.Value = 70`, `.Variant = "primary"` |

4. **Translate Modifier & Utility Classes to Native Properties**:
   * **Color Roles**: `btn-primary` -> `.Variant = "primary"`; `alert-error` -> `.Variant = "error"`; `badge-secondary` -> `.Variant = "secondary"`.
   * **Styles**: `btn-outline` -> `.Style = "outline"`; `btn-ghost` -> `.Style = "ghost"`; `btn-soft` -> `.Style = "soft"`.
   * **Sizing Tokens**: `btn-sm` / `input-sm` -> `.Size = "sm"`; `btn-lg` -> `.Size = "lg"` (default touch target is `48dip` via `AddToParent`, never direct `.Height = N`).
   * **Border Radii**: `rounded-box` $\rightarrow$ `.Rounded = "rounded-box"`; `rounded-full` $\rightarrow$ `.Rounded = "rounded-full"`.
   * **Grouping**: `<div class="join">` $\rightarrow$ Side-by-side layout math placing contiguous buttons/inputs on same `Y` coordinate with `0` or minimal gap.

5. **Mount Inside Native `RenderContent(W, H)` Flow**:
   * Mount all scrollable components into `pageScroll.Panel`.
   * Advance vertical cursor: `curY = curY + comp.GetComputedHeight + gap`.
   * Finalize with `pageScroll.AutoFit` (0 arguments).

---

### Concrete Web HTML $\rightarrow$ Native B4X Translation Example

#### Web DaisyUI HTML Input:
```html
<nav class="navbar bg-base-100 shadow-md">
  <div class="flex-1">
    <a class="btn btn-ghost text-xl">App Title</a>
  </div>
  <div class="flex-none">
    <button class="btn btn-circle btn-ghost">
      <svg class="w-6 h-6" fill="none" viewBox="0 0 24 24">...</svg>
    </button>
  </div>
</nav>

<div class="p-4 space-y-4">
  <div class="card bg-base-100 border shadow-sm">
    <div class="card-body">
      <h2 class="card-title">Account Security</h2>
      <fieldset class="fieldset">
        <legend class="fieldset-legend">Credentials</legend>
        <label class="label">Email Address</label>
        <input type="email" placeholder="user@domain.com" class="input input-bordered w-full" />
      </fieldset>
      <div class="card-actions justify-end">
        <button class="btn btn-primary w-full">Update Settings</button>
      </div>
    </div>
  </div>
</div>
```

#### Native B4X Implementation:
```vb
Private Sub B4XPage_Created (Root1 As B4XView)
    Root = Root1
    
    ' Pinned Navbar
    navbar.Initialize(Me, "navbar")
    navbar.AddToParent(Root, 0, 0, Root.Width, 64dip)
    navbar.Title = "App Title"
    navbar.AddButtonIconToEnd("bellBtn", 36dip, "bell", 0xFF000000, True)
    
    ' Content Viewport
    pageScroll.Initialize(Me, "pageScroll")
    pageScroll.AddToParent(Root, 0, 64dip, Root.Width, Root.Height - 64dip)
    
    RenderContent(pageScroll.UsableWidth, pageScroll.Height)
    navbar.BringToFront
End Sub

Private Sub RenderContent(W As Float, H As Float)
    pageScroll.Clear
    
    Dim pad As Int = pageScroll.PagePadding
    Dim gap As Int = pageScroll.YGap
    Dim maxW As Int = W
    Dim curY As Int = pad
    
    ' Card Container
    Dim cardSec As B4XDaisyCard
    cardSec.Initialize(Me, "cardSec")
    cardSec.AddToParent(pageScroll.Panel, pad, curY, maxW, 230dip)
    cardSec.Title = "Account Security"
    cardSec.Shadow = "sm"
    
    ' Inner Fieldset
    Dim fsetCreds As B4XDaisyFieldset
    fsetCreds.Initialize(Me, "fsetCreds")
    fsetCreds.AddToParent(cardSec.getBodyContainer, 8dip, 44dip, maxW - 16dip, 100dip)
    fsetCreds.Legend = "Credentials"
    
    ' Email Input inside Fieldset
    Dim txtEmail As B4XDaisyInput
    txtEmail.Initialize(Me, "txtEmail")
    txtEmail.AddToParent(fsetCreds.GetContentPanel, 8dip, 28dip, maxW - 32dip, 48dip)
    txtEmail.LabelAbove = "Email Address"
    txtEmail.Placeholder = "user@domain.com"
    
    ' Primary CTA Button inside Card
    Dim btnUpdate As B4XDaisyButton
    btnUpdate.Initialize(Me, "btnUpdate")
    btnUpdate.AddToParent(cardSec.getBodyContainer, 8dip, 160dip, maxW - 16dip, 48dip)
    btnUpdate.Text = "Update Settings"
    btnUpdate.Variant = "primary"
    
    curY = curY + cardSec.GetComputedHeight + gap
    pageScroll.AutoFit
End Sub
```

---

## 👁️ 2. UI Screenshot & Image Vision Engine (6-Stage Protocol)

**Source Precedence & Anti-Flourish Rule:** Resolve visual choices in strict order: (1) explicit user prompt or faithful reference image, (2) approved `Visual Direction` or local `DESIGN.md`, (3) `B4XDaisyVariants` defaults. Preserve every visible element without adding unshown tabs, cards, or quick actions on compact/single-screen designs, and suppress generic DaisyUI flourishes (such as default `"primary"` navbars or `Shadow="md"` cards) when the prompt or reference calls for flat lines, dark translucency, minimalist cream cards, or thick neo-brutalist borders.

When converting mobile screenshots or visual designs, execute through 6 systematic vision stages:

```text
STAGE 0: Semantic Region Classification (anti-cargo-culting gate)
   ↓
STAGE 1: Spatial Inset & Shell Segmentation
   ↓
STAGE 2: Semantic Color & Theme Extraction
   ↓
STAGE 3: Hierarchical View Tree Construction
   ↓
STAGE 4: Dynamic State & Geometry Formulation
   ↓
STAGE 5: Native B4X Code Generation & Verification
   ↓
STAGE 6: Screenshot-vs-Reference Comparison & Correction
```

### Rule: Classify Semantics First, Never Pixels Directly

A visual region in the reference image is a **semantic area**, not a component. Do not map pixels directly to views ("I see a rounded rectangle, therefore `B4XDaisyCard`"). Instead, determine what the region *means* before choosing its native expression:

| Visual appearance | Semantic question | Possible native expressions |
| :--- | :--- | :--- |
| Rounded container with a title and body | "Is this a *self-contained object the user compares or acts on*, or just a *grouped section of related controls*?" | `B4XDaisyCard` / `B4XDaisyInfoCard` — or `B4XDaisyDivision` + heading, or `B4XDaisyFieldset` |
| Outlined box around several inputs | "Is this a *form grouping* with a legend?" | `B4XDaisyFieldset` (not Card) |
| Row of icon + text repeating | "Is this a *data list* the user scans/acts on, or *static copy*?" | `B4XDaisyList` — or `B4XDaisyText` stack |
| Large area of color at top | "Is this an *attention hook* (hero) or just a *header*?" | `B4XDaisyHero` — or `B4XDaisyNavbar` |
| Pill-shaped label | "Does it *convey status* or is it *interactive filtering*?" | `B4XDaisyBadge` — or `B4XDaisyFilter` / `B4XDaisyBadgeGroupSelect` |

Misclassification shows up later as wrong interaction models (a Card cannot be filtered; a Fieldset has no actions panel). When in doubt, check the intent-level mapping in [`intent-to-component.md`](intent-to-component.md) before Stage 5.

### Stage 0: Semantic Region Classification (Anti-Cargo-Culting Gate)
Use the screenshot engineer's visual evidence recorded in the canonical screen contract as the region inventory; do not repeat image reconnaissance or create a second census. For each region, answer the semantic questions above and record its meaning before choosing a native expression. The screenshot engineer does not select components. Only after the regions have semantic labels should composition proceed to Stage 1.

### Stage 1: Spatial Inset & Shell Segmentation
1. **Top Inset (Status + Navbar):** Pinned title/action bar detected $\rightarrow$ Map to `B4XDaisyNavbar` (`Top = 0, Height = 56dip` — matches `screen-contract.template.md` inset contract).
2. **Bottom Inset (Navigation Dock / Tabs):** Pinned bottom tab bar detected $\rightarrow$ Map to `B4XDaisyDock` (`Top = Root.Height - 64dip, Height = 64dip`).
3. **Floating primary action:** Circular button overlapping the bottom-right $\rightarrow$ `B4XDaisyFab` pinned to `Root` (never inside `pnlHost`).
4. **Scrollable Content Viewport:** Vertical area between insets $\rightarrow$ Map to `B4XDaisyPageScroll` (`Top = 56dip, Height = Root.Height - 56dip - 64dip`).
5. Record each inset decision in the reasoning trace; the orchestrator audits it at Gate 6/7.

### Stage 2: Semantic Color & Theme Extraction
Extract roles, not hex values. Fill this worksheet per screenshot and carry it into the Screen Contract:

| Extracted visual element | Ask | Assign token |
| :--- | :--- | :--- |
| Dominant interactive button + active tab | "Which color is *reserved for the one primary action*?" | `Variant = "primary"` |
| Badges, tags, secondary highlights | "What accents *support* without competing?" | `"secondary"` / `"accent"` |
| Card and page surfaces | "What is the background hierarchy (page vs card vs input)?" | `"base-100"` / `"base-200"` / `"base-300"` |
| Green / red / yellow / blue indicators | "Which semantic feedback role does each serve?" | `"success"` / `"error"` / `"warning"` / `"info"` |
| Overall lightness/darkness | "Is the reference dark-mode?" | Theme selection via `B4XDaisyVariants` (`colors-and-themes.md`) |

* Never hardcode an extracted hex in a component setter. Map to the closest semantic token per [`design-tokens.md`](design-tokens.md); custom hex is only acceptable when no token matches and the user approved it.

### Stage 3: Hierarchical View Tree Construction
Build an explicit parent-child native view tree before writing any layout code:

```text
Root (B4XPage)
├── B4XDaisyNavbar                ← pinned top inset (Stage 1)
├── B4XDaisyPageScroll (pnlHost)  ← scrollable viewport
│   ├── [Stage 0 Region 1] → component
│   ├── [Stage 0 Region 2] → component (mount children via getBodyContainer / getContentView)
│   └── ...
└── B4XDaisyDock / B4XDaisyFab    ← pinned bottom inset
```

Rules:
1. Every Stage 0 region appears exactly once as a node. Orphan regions = missed segmentation; revisit Stage 0.
2. Child views mount inside the parent's exposed content panel (`getBodyContainer`, `getContentView`), never directly on `pnlHost` when the parent is a container component.
3. Verify every chosen component exists in [`component-manifest.md`](component-manifest.md). If it is Demo-referenced, inspect the linked source and confirm actual use of the relevant API before relying on that pattern.

### Stage 4: Dynamic State & Geometry Formulation
1. Convert visual spacing to the token scale (`dip = step × 4dip`, [`design-tokens.md`](design-tokens.md) §2): estimate gaps as `YGap` (8–20dip by density level, `creative-director.md` §2) and page padding as `PagePadding` (16/20dip).
2. Compile the sequential Y-cursor layout math: `curY = curY + comp.GetComputedHeight + gap`.
3. Enforce `≥ 48dip` on every interactive region (`RULE-INTERACT-003`); if the reference shows a smaller target, widen it and note the deviation.
4. Identify dynamic states the screenshot implies (loading placeholders, empty regions, badges) and add the missing states per Screen Contract §6 — a screenshot only shows the Populated state.

### Stage 5: Native B4X Code Generation & Verification
1. Assemble pure native B4X code: `Initialize` → `AddToParent` → property setters (creation order per [`component-creation-patterns.md`](component-creation-patterns.md)).
2. Cite `RULE-*` IDs in the reasoning trace.
3. Run `b4x-verify` (`pre-scan.ps1` → `verify-conformance.ps1`) to ensure conformance; repair until PASS.

### Stage 6: Screenshot-vs-Reference Comparison & Correction
The reference is not "done" until the rendered result is compared against it:

1. **Build + install** (`b4x-verify` Gate 5), then capture the generated screen (`capture-screens.ps1`) at the reference dimensions and orientation when available. Otherwise use the closest available device viewport and record the difference.
2. **Compare** generated PNG against the reference image on: inset placement (navbar/dock/FAB), section order, every Stage 0 region and legible label, relative geometry and spacing, color-role mapping, visible icon/asset completeness and framing, and chart/proportional-graphic structure when present. Use a side-by-side view; an image-diff overlay may locate mismatches but is diagnostic, not a numeric pass threshold.
3. **Correct criteria** — a mismatch requires a fix ticket when:
   - A Stage 0 semantic region rendered as a different component than the tree says.
   - A color appears as arbitrary hex instead of its assigned token.
   - Section order or inset geometry deviates from Stage 1.
   - The 4/5 required states from the Screen Contract are missing.
4. Keep a concise mismatch list ordered by visual impact. Route fixes through the existing fix-ticket and unlock flow, then re-render and re-compare through the orchestrator remediation loop (maximum 3 attempts per gate and screen scope). If the cap is reached, record the remaining mismatches and their impact in the UX review report; do not claim a close match while material differences remain.

---

## 📐 3. Figma Auto-Layout $\rightarrow$ Native B4X Engine

| Figma Specification | Native B4X Equivalent & Geometry Math |
| :--- | :--- |
| **Vertical Auto-Layout (`gap: 16px`)** | Sequential Y-cursor: `curY = curY + comp.GetComputedHeight + 16dip` |
| **Horizontal Auto-Layout (2-Column Grid)** | Side-by-side math: `colW = (maxW - 12dip) / 2`; Column 2 `Left = pad + colW + 12dip` |
| **Horizontal Metric Row** | `B4XDaisyStat (Orientation = "horizontal")` |
| **Filter / Tag Chips** | `B4XDaisyBadgeGroupSelect` or `B4XDaisyFilter` |
| **Corner Radius ($12\text{px}$)** | `Rounded = "rounded-box"` (or `rounded-field`) |
| **Drop Shadow / Elevation** | `Shadow = "sm"` (or `"md"`) on `B4XDaisyCard` |
| **Sticky Action Footer** | Pinned bottom panel or `B4XDaisyDock` |

---

## 📋 4. Conversion Decision Matrix

| Input Format | Primary Strategy | First Reference Document |
| :--- | :--- | :--- |
| **Web HTML / JSX** | Strip HTML/DOM $\rightarrow$ Map DaisyUI classes to B4X types $\rightarrow$ Mount in `RenderContent` | [`daisyui-native-compatibility.md`](daisyui-native-compatibility.md) |
| **Screenshot / Mockup Image** | 6-Stage Vision Decomposition (semantic regions → insets → tree → tokens → B4X → compare) | [`conversion-workflows.md`](conversion-workflows.md) |
| **Wireframe / Hand Sketch** | Semantic region classification only — no style extraction → layout intent → component tree | [`conversion-workflows.md`](conversion-workflows.md) §5 |
| **Figma Component Spec** | Frame auto-layout math $\rightarrow$ Spacing tokens $\rightarrow$ Native B4X layout | [`design-tokens.md`](design-tokens.md) |
| **REST / PocketBase Data** | 4-State UI pattern (Loading, Populated, Empty, Error) | [`ux-master-doctrine.md`](ux-master-doctrine.md) |

---

## ✏️ 5. Wireframe / Hand-Sketch Interpretation Protocol

A rough sketch or wireframe is a **layout-intent** input, not a style input. A good native B4X screen must not require a beautiful reference — this is the lowest-fidelity supported entry point.

1. **Run Stage 0 only for structure.** Classify each sketched region semantically (form grouping, list, nav inset, primary action) exactly as for screenshots. Do **not** extract colors, shadows, radii, or typography — sketches carry none reliably.
2. **Skip Stage 2.** Assign neutral/default theme tokens (`base-100` surfaces, one `primary` action) unless the user supplied brand colors; if unspecified, ask once rather than inventing a palette.
3. **Run Stages 1, 3, 4, 5 as normal** (insets → view tree → geometry → code → verify), then the Stage 6 comparison uses the *sketch* as the structural reference: section order, inset presence, and region count must match; visual polish differences do not count as mismatches.
4. **Ask, don't guess, on ambiguity.** A sketch box can mean Card, Fieldset, List row, or plain grouping — if the drawing cannot disambiguate, apply the semantic questions in §2's anti-cargo-culting rule and state the interpretation chosen in the reasoning trace.

---

## 🧰 B4X & B4A Code Generation Conventions

Apply the B4X and B4A coding conventions in [b4x-code-generation-conventions.md](b4x-code-generation-conventions.md) when converting or generating source. B4XDaisyUIKit screen composition and UI execution currently target **B4A/Android only**; any B4J references in component code represent future roadmap projections.

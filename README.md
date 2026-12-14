# ⚡ B4XDaisyUIKit-Skills

> **Supercharge Claude Code, Antigravity, OpenCode, Codex & AI Coding Agents to build 100% native B4A (Android) apps with DaisyUI / Tailwind CSS design semantics.**

[![B4X Forum Thread](https://img.shields.io/badge/B4X_Forum-Thread_#171762-007ACC?style=flat&logo=android)](https://www.b4x.com/android/forum/threads/ai-skills-b4xdaisyuikit-skills-supercharge-claude-to-code-b4xdaisyuikit-instantly-beta.171762/)
[![GitHub Release](https://img.shields.io/badge/Release-v15.00-blue.svg)](https://github.com/Mashiane/B4XDaisyUIKit-Skills/releases)
[![Skills Suite](https://img.shields.io/badge/Skills-10_Modules-purple.svg)](#-skill-suite-architecture--capability-matrix)
[![API Catalog](https://img.shields.io/badge/API_Catalog-107_Entries-brightgreen.svg)](skills/b4xdaisyuikit/references/component-api.json)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

---

## 📖 Overview

**`B4XDaisyUIKit-Skills`** is an AI agent skill suite for **[B4XDaisyUIKit](https://github.com/Mashiane/Sithaso-B4XDaisy-UIKit---Native-Android-Components-inspired-by-DaisyUI)**. It guides agents through planning, scaffolding, native UI composition, source verification, builds, runtime review, and regression work for B4A applications. Component APIs are grounded in extracted library declarations and linked demo references; a reference alone does not mean an app has compiled or run.

The suite provides reusable workflows, component references, and verification gates. It helps agents avoid unsupported APIs and report what they checked. Build and runtime success are established only when those checks are actually run.

### Compatibility Matrix

| AI Tool / Platform | How It Works | Quick Setup Summary |
| :--- | :--- | :--- |
| **Claude Code** | Official CLI Plugin Marketplace | Run `/plugin marketplace add Mashiane/B4XDaisyUIKit-Skills` -> `/plugin install b4xdaisyuikit-skills` |
| **GitHub Copilot** | VS Code / JetBrains / Visual Studio | Copy `.github/copilot-instructions.md` and `skills/` into your project folder |
| **OpenCode** | Local Terminal Agent (`opencode`) | Copy `skills/` into your project root; OpenCode auto-detects it |
| **Google Antigravity IDE** | AI Pair Programming IDE | Copy `skills/` into `.agents/skills/` in your workspace root |
| **Cursor** | AI Code Editor | Add `.cursorrules` pointing to `.github/copilot-instructions.md`; copy `skills/` |
| **Windsurf** | Codeium Cascade Agent | Add `.windsurfrules` pointing to `.github/copilot-instructions.md`; copy `skills/` |
| **Aider** | CLI Terminal Pair Programmer | Start with `aider --read .github/copilot-instructions.md` |
| **Cline & Roo Code** | Autonomous VS Code Agent Extension | Create `.clinerules` with contents of `.github/copilot-instructions.md` |
| **Continue.dev** | Open-Source IDE Extension | Add instructions to `systemMessage` in Continue Settings |
| **OpenAI / ChatGPT Web** | Custom GPT / ChatGPT Projects | Paste `.github/copilot-instructions.md` into Project Instructions; upload reference files from `skills/b4xdaisyuikit/` |

## 📝 Changelog

### 15.00 (Native Design Quality, Contract Planning & Verification)

Compared with the [previous GitHub version, v14.90](https://github.com/Mashiane/B4XDaisyUIKit-Skills/tree/v14.90), this release reflects the files in the packaged `dist/` tree.

#### 🎨 Product-specific app design
- Require three distinct, product-grounded visual routes for a new app in both `b4x-application-planner` (`screen-contract.template.md`) and `b4xdaisyuikit` Stage 3, recording the selected direction, composition, and hero moment in the canonical screen contract.
- Review rendered screens for product character and a useful hero moment using `anti-slop.md` (`audit`/`polish`/`review`/`distill` modes, 3-finding cap) and the six-dimension G6 rubric in `design-quality-playbook.md` (linked directly from `b4xdaisyuikit` Stage 6 and `b4x-verify` Phase 2 / `ux-review.md`).
- Replace fixed color and effect bans with role-based checks across `SKILL.md` and `design-quality-playbook.md`: semantic tokens stay the default while coordinated palettes and expressive treatments are allowed when directed and contrast-checked.
- Add chart-to-legend proximity checks (`~8–16dip` spacing, flagging `>= 24dip` floating gaps) for `SithasoMPACharts` radial/pie cards in `design-quality-playbook.md` and `ux-review.md`.
- Guide motion by purpose, including feedback, focus, orientation, and continuity.

#### 🧭 Contract-owned delivery
- Add canonical application, feature, and screen contract templates, plus feature implementation/state templates and regression impact/report templates.
- Move shared contract artifacts out of the orchestrator's nested copies and into the planning, implementation, and regression skills that own them.

#### 🧱 Native layout and verification
- Add `B4XDaisyRow`, `B4XDaisyColumn`, and `B4XDaisyScaffold` guidance, with a tenth cookbook for declarative auto-layout.
- Refresh B4X project bootstrap templates and component guidance for the current library surface.
- Refine screenshot capture, keyboard/IME checks, and post-build visual review so implementation can be assessed against the approved screen direction.

#### 📦 Distribution inventory
- This package contains 9 production skills, 111 component guidance files, 10 cookbooks, and 25 doctrine references. Its API catalog contains 107 class entries.

### 14.90 (Comprehensive Major Release: Parity Benchmark, Anti-Slop, Default Traps & Negative Knowledge)

This release expanded the previously published 8-skill suite (`v1.4.x` / `v1.4.9`) with native component parity documentation, formal anti-patterns, verification tooling, and mobile design guidance.

#### 🎯 Upstream daisyUI v5 Native Parity Benchmark (100.0% - 68/68 Components)
- **Automated Parity Benchmark Harness**: Added `benchmarks/run_native_parity.py` and comprehensive report `references/daisyui-parity-benchmark.md`.
- **100% Native Mapping**: Audited all 68 upstream daisyUI v5 web components against native B4X custom views. Confirmed **100.0% mapped coverage** through direct native components or verified composition patterns.
- **Native Implementation Matrix**: Documented native Android mappings for every upstream component category: Actions, Data Display, Navigation, Feedback, Layout, and Data Input.
- **Machine-Readable Audit Trail**: Preserved raw benchmark JSON evidence at `benchmarks/daisyui-parity/native_parity_results.json`.

#### 🛡️ Component Default Traps & Blindspots Reference (`references/component-default-traps.md`)
- **Full Library AST & Property Audit**: Scanned all 107 native custom view `.bas` files and 1,591 `#DesignerProperty` directives.
- **58 Content / Text Traps**: Cataloged components that render unwanted placeholder text (e.g. `"Text"`, `"Item"`, `"Badge"`, `"Title"`) unless explicitly cleared or bound.
- **177 Structural False Defaults**: Identified booleans default-set to `False` (e.g. `HasIcon`, `ShowClose`, `Bordered`) that require explicit activation in contracts.
- **206 Layout & Sizing Constraints**: Identified default dimensions, fixed aspect ratios, and badge offsets requiring dynamic layout adjustments via vertical accumulators.
- **Defensive Generation Patterns**: Provided agents with concrete code recipes to eliminate phantom defaults and visual artifacts in generated UIs.

#### 🚫 Formalized Negative Knowledge Registry (`NEG-001` – `NEG-050`)
- **Numbered Anti-Pattern Guardrails**: Introduced 50 citeable negative knowledge rules in `references/negative-knowledge.md` across 6 core domains:
  - *Web/DOM Leaks (`NEG-001` - `NEG-004`)*: Hard prohibitions on HTML tags, CSS styling strings, and WebView wrapping.
  - *Geometry & Layout Math (`NEG-005` - `NEG-012`)*: Strict vertical accumulator math (`y = y + h + gap`), dynamic coordinate calculation, and scroll containers.
  - *Component API Inventions (`NEG-013` - `NEG-023`)*: Banned hallucinated methods, direct `.Width`/`.Height` mutations, and undeclared event hooks.
  - *Mobile Touch & Hierarchy Traps (`NEG-024` - `NEG-032`)*: Parent scroll disallowance enforcement and gesture conflict prevention.
  - *Styling & Theming Hallucinations (`NEG-033` - `NEG-042`)*: Explicit theme token resolution and native palette binding.
  - *B4X Language & Lifecycle Pitfalls (`NEG-043` - `NEG-050`)*: Strict Hungarian parameter naming, gated debug logging in `Catch` blocks, and type placement inside `Class_Globals`.
- **Static Gate Pre-Scan Integration**: Wired rule IDs directly into `skills/b4x-verify/references/pre-scan.ps1` for immediate failure detection before compilation.

#### 🎨 Anti-Slop & Mobile Design Quality Playbooks
- **Anti-Slop Review (`references/anti-slop.md`)**:
  - Defined four focused modes: *Surface Elevation*, *Micro-Interactions*, *Visual Hierarchy*, and *Mobile Calibration*.
  - Enforced a 3-finding cap per review pass to focus on high-impact ergonomics.
  - Set mobile calibration guidance for touch targets, thumb-zone placement, and visual density.
- **Design Quality Playbook (`references/design-quality-playbook.md`)**:
  - Introduced a Mobile Creative Brief for intent, palette, typography, spatial rhythm, and key states.
  - Scored five rendered-screen dimensions (0–4): Intent Alignment, Spatial Rhythm, Hierarchy & Typography, Feedback & Motion, and Native Integration.
  - Set the G6 threshold at 16/20 with no zero-rated dimensions.

#### 🔒 Quality Ratchet Architecture & Tooling (`CONSTRAINTS.md`)
- **Automated Enforcement**: Implemented `tools/check-constraints.ps1` with `-Strict` mode to prevent backward documentation drift.
- **Enforced Metric Floors**: Mechanically locks repository metrics at:
  - Documented Components: $\ge 108$ (at v14.90: 108)
  - Reference Guides: $\ge 20$ (currently 25)
  - Domain Cookbooks: $\ge 9$ (at v14.90: 9)
  - Formalized Negative Rules: $\ge 50$ (currently 50)
  - Upstream daisyUI v5 Parity: $\ge 95\%$ (at v14.90: 100.0% mapped)
  - Validation Errors: 0

#### 🧹 Code Smells & Engineering Standards (`b4x-code-smells`)
- **Expanded Suite**: Added `b4x-code-smells` skill providing detection and remediation recipes for 20 common mobile anti-patterns.
- **Naming & Shadowing Guardrails**: Standardized Hungarian type-prefixed naming (`sText`, `iLeft`, `bEnabled`, `vParent`, `mProps`, `lstItems`, `bmpImage`, `joView`) to prevent compiler shadowing.
- **Error Handling Integrity**: Gated logging on all `Catch` blocks (`If B4XDaisyApp.DebugLogs Then Log(...)`), completely eliminating empty catch blocks across the codebase.

#### 📚 Expanded Doctrine Reference Library (20 → 25 References)
- Added 5 new authoritative references to `skills/b4xdaisyuikit/references/`:
  - `negative-knowledge.md`
  - `component-default-traps.md`
  - `daisyui-parity-benchmark.md`
  - `anti-slop.md`
  - `design-quality-playbook.md`

### 1.4.9 (changes since 1.4.8)

- **Build screens from visual references.** Added `b4x-screenshot-engineer` for single images or screenshot folders. It inventories screens and variants, records observed details separately from inference, and hands contract-ready visual evidence to the planner and native UI skill. It supports faithful references, inspiration adapted to the destination app's design system, and current-screen comparisons against a separately identified target.
- **Inspect Android screens through the UI hierarchy.** `b4x-verify` now includes compact UI snapshots plus text, content-description, and resource-ID lookup and wait-for-element actions. Results include visible labels, classes, bounds, centers, and common interaction flags, making accessible controls addressable without guessing coordinates.
- **Run guarded, repeatable navigation.** `navigate.ps1` accepts a small JSON plan for waits, unique-selector taps, coordinate taps, swipes, allowlisted key events, and bounded text entry. State-changing steps require a new postcondition; ambiguous targets or failed checks stop the plan. It writes structured JSON evidence and can capture a screenshot after each verified step.
- **Improve device and canvas workflows.** Verification helpers support explicit device selection, bounded tap/swipe/text input, screenshot capture, coordinate scaling from screenshot pixels to device dimensions, color-cluster targeting for canvas-rendered content, and crash/logcat diagnostics. Prefer hierarchy selectors when available; use fresh screenshots and visual/color evidence when the content is not exposed in the hierarchy.
- **Expand deterministic screenshot routing.** The registry now recognizes requests to recreate, adapt, take inspiration from, add screens from, or compare screenshots. Existing-app requests route through impact and regression safeguards; new-app requests can include the bootstrap workflow.
- **Refresh the production suite to eight skills.** The capability matrix and router document the new screenshot workflow alongside planning, scaffolding, implementation, native composition, verification, regression, and orchestration.


---

## 🧭 Failure Modes and Guardrails

The table summarizes common risks in prompt-driven B4A UI work and the guardrails this suite provides. It is a capability overview, not a measured benchmark.

| Dimension | Generic LLM (Without Skills) ❌ | With B4XDaisyUIKit-Skills ✅ |
| :--- | :--- | :--- |
| **Technology Stack** | May apply web DOM or CSS assumptions to a native app. | Guides composition with native B4X views and B4XDaisyUIKit components; compilation is confirmed by running the build gate. |
| **API Accuracy** | May invent methods or properties that the library does not expose. | Uses the packaged component API catalog, with **107 class entries** and **111 component guidance files** including negative-knowledge guides. |
| **Layout Math** | Relies on CSS box models or magic numbers; components overlap or clip off-screen. | Enforces **vertical accumulator math** (`y = y + h + gap`), virtualized recycling lists, and screen boundaries. |
| **UX & Ergonomics** | Violates mobile laws: tiny 20dp buttons, unreadable low-contrast text. | Enforces **Fitts's Law** ($\ge 48\text{dp}$ touch targets), **Hick's Law** ($\le 5$ nav items), and **WCAG 2.2 AA** ($\ge 4.5:1$ contrast). |
| **Lifecycle & Safety** | Crashes on view tree parent touch stealing or missing initialization. | Implements **parent scroll disallowance** and standard 14 base properties across all custom views. |
| **Delivery Reliability** | Changes can reach a device without clear evidence of what was checked. | Provides staged static, build, runtime, UX, and regression gates; only completed checks count as evidence. |

---

## 🧭 Intent & Task Router ("When to Use What")

AI agents and developers can route directly to the appropriate starting skill based on task keywords and intent:

<!-- AUTOGEN_ROUTER_START -->
| User Intent / Task Keywords | Recommended Starting Skills | Why This Order? | Rejected / Why Not? |
| :--- | :--- | :--- | :--- |
| **new app, greenfield, scaffold, project file, B4XMainPage** | b4x-project-bootstrap, b4xdaisyuikit, b4x-verify | shell first, then composition, then gate | b4x-regression (no existing behavior to protect) |
| **login screen, auth flow, form validation** | b4x-application-planner, b4xdaisyuikit, b4x-verify | auth touches requirements + contract before composition | b4x-project-bootstrap (not greenfield) |
| **navigation shell, navdock, multi-page app, back behavior** | b4x-application-planner, b4xdaisyuikit, b4x-project-bootstrap, b4x-verify | shell structure + composition + gate | b4x-regression (greenfield, nothing to regress) |
| **plan app, feature planning, requirements, architecture** | b4x-application-planner (+ orchestrator for full build) | contract set before code; no contract = no gen | b4x-feature-engineer (no contract yet), bootstrap (plan before shell) |
| **implement feature, vertical slice, connect screen** | b4x-feature-engineer, b4xdaisyuikit, b4x-verify | slice needs domain + gate | bootstrap (not greenfield), orchestrator (single feature, not release) |
| **compose UI, screen, form, dashboard, navbar, modal, DaisyUI native** | b4xdaisyuikit, b4x-verify | domain generation + conformance gate | generic styling skill (platform mismatch; authority 6 loses to 2) |
| **chart, charts, charting, line/bar/pie/donut chart, data visualization** | b4x-chart + SithasoMPACharts + SithasoMPACharts-Skills + b4xdaisyuikit; b4x-verify when implementing | `b4x-chart` routes charting to `SithasoMPACharts` + its skills while `b4xdaisyuikit` composes surrounding native cards | inventing a B4XDaisy chart API or approximating analytical charts with summary widgets |
| **screenshot to app, recreate screenshot, wireframe to B4A, add screen from screenshot** | b4x-screenshot-engineer + b4x-application-planner + b4xdaisyuikit + b4x-verify; add b4x-project-bootstrap for a new app and b4x-regression for an existing app | visual evidence → canonical screen contract → verified native mapping → appropriate app gates | image-to-code workflow (skips contracts, API truth, or existing-app impact) |
| **adapt another app's screenshot, use screenshot as inspiration** | b4x-screenshot-engineer + b4x-application-planner + b4xdaisyuikit + b4x-verify when implementing | extract structure and hierarchy while preserving the destination app's approved design system | faithful brand copy when the user asked for adaptation |
| **compare current app screenshot with target** | b4x-screenshot-engineer + b4x-regression + b4xdaisyuikit + b4x-verify when changing the app; b4x-verify for review only | classify current-state evidence, protect existing behavior, and review the rendered result against the target | treating the current screenshot as the target without user intent |
| **verify, conformance, invented API, module wiring, before build** | b4x-verify | static gate before compile | — (gate never skipped; failed gate blocks) |
| **release, ship app, end-to-end, full app, screen contract** | b4x-orchestrator + all depends | thin sequencer owns G0-G8 for multi-scope release | single-component shortcut (release requires full gate chain) |
| **change existing app, fix, regression, impact** | b4x-regression, b4x-verify | baseline → impact → targeted + smoke | bootstrap (not greenfield), planner (unless contract changes) |
<!-- AUTOGEN_ROUTER_END -->

---

## 🗺️ Skill Suite Architecture & Capability Matrix

The suite includes 10 production skills (plus 1 authoring skill, `sd5-book-to-skill`, in the source repo) with strict authority tiers (mirroring `ENGINEERING-CONSTITUTION.md` Art I):

<!-- AUTOGEN_SKILLS_START -->
| Skill | Authority | Category | When to Use (Triggers) | Core Objective & Output |
| :--- | :---: | :---: | :--- | :--- |
| **b4x-application-planner** | L4 | planning | build app, create application, mobile app, b4a app, feature planning... | Plan a complete B4A application or substantial feature before implementation. Produces traceable application, feature, domain, data, navigation, screen, and acceptance contracts without inventing B4XDaisyUIKit or backend APIs. Enforces engineering constitution gates G0-G8 per GATE-STATE-MACHINE.md. |
| **b4x-chart** | L2 | domain | chart, charts, charting, line chart, bar chart... | Thin routing skill for native Android charting in B4A/B4XPages. Routes chart rendering to SithasoMPACharts while keeping surrounding native cards, legends, and theme integration grounded in B4XDaisyUIKit and b4x-verify. |
| **b4x-code-smells** | L4 | quality | code-smell, quality, refactoring, validation, clean-code... | Detect and remediate code smells from codesmells.org catalog across B4XDaisyUIKit skills and generated B4A code |
| **b4x-feature-engineer** | L4 | implementation | implement feature, add feature, build feature, b4x feature, CRUD feature... | Implement a B4A application feature as a traceable vertical slice from contract through domain, data, state, native UI, navigation, errors, acceptance tests, and verification. |
| **b4x-orchestrator** | L4 | orchestration | orchestrate, release gate, first-time-right, ship app, build full app... | Thin orchestration layer for First-Time-Right delivery. Enforces contract → generate → pre-scan → verify-conformance → build → build-watch → capture → ux-review → remediation loop with hard exit codes. Use when building a complete app, releasing a screen, or needing a release-blocking gate instead of advisory checks. |
| **b4x-project-bootstrap** | L4 | scaffolding | new app, new project, scaffold app, bootstrap b4x, b4xmainpage... | Use when scaffolding a brand-new native Android app built on the B4XDaisyUIKit component library, when creating a new B4A project folder from scratch, or when wiring B4XMainPage shell + .b4a project file + install script for an app. Produces the standard bootstrap shell (loader, SweetAlert, animation, pin-to-home) ready for page composition. |
| **b4x-regression** | L4 | quality | regression, modify existing app, refactor, bug fix, verify change... | Safely change an existing B4A application by establishing a baseline, analyzing impact, running targeted and critical-journey regression checks, and producing release evidence. |
| **b4x-screenshot-engineer** | L3 | visual-analysis | screenshot to UI, screenshot to app, recreate mobile screen, build from screenshot, add screen from screenshot... | Reconstruct mobile app screenshots or wireframes as contract-ready visual evidence for native B4A screens built with B4XDaisyUIKit. Use when screenshots are supplied as design references; use b4x-verify for post-build review of rendered screens. |
| **b4x-verify** | L4 | verification | verify app, conformance check, invented api, module wiring, NumberOfModules... | Use when validating a generated B4XDaisyUIKit user interface app before build (conformance / compile-readiness / static layout gate), inspecting or navigating a built app on an Android device, OR when running a post-build visual UX review of rendered screens against supplied screenshot references, approved visual direction, Nielsen heuristics, Material Design, and WCAG 2.2 AA. |
| **b4xdaisyuikit** | L2 | domain | b4xdaisy, b4x page, b4a screen, compose ui, daisyui native... | Native Android UI/UX composition from B4XDaisyUIKit (111 component guidance files, 10 chapters, 28 references). |
<!-- AUTOGEN_SKILLS_END -->

---

## 🔄 First-Time-Right (FTR) Delivery Pipeline (G0 → G8)

For complete multi-screen applications or release cycles, `b4x-orchestrator` sequences the lifecycle gates defined in `docs/architecture/GATE-STATE-MACHINE.md`. Planning produces the draft plan and contracts before G0 is evaluated.

```text
USER REQUIREMENT
   │
   ▼ PLAN (before G0)
b4x-application-planner ──► Drafts application plan and traceable contracts
   │
   ▼ [G0: Requirements]
verify-contract         ──► Validates contract index and requirement traceability
   │
   ▼ [G1: Architecture]
b4x-project-bootstrap   ──► Aligns project shell and pages with the approved navigation architecture
   │
   ▼ [G2: Feature Implementation + UI Conformance]
b4x-feature-engineer    ──► Implements vertical slices; b4xdaisyuikit composes reference-grounded native UI
   │
   ▼ [G3: Static Source Integrity]
b4x-verify              ──► Pre-scan, then conformance checks for APIs, wiring, and layout
   │
   ▼ [G4: Compilation]
install.ps1             ──► B4ABuilder compiles the APK (exit 0 required); adb deploys it for G5
   │
   ▼ [G5: Runtime]
build-watch             ──► Confirms launch, runtime health, and acceptance scenarios
   │
   ▼ [G6: UX]
b4x-verify              ──► Captures and reviews screens against UX criteria
   │
   ▼ [G7: Regression Audit]
b4x-regression          ──► Runs impact-scoped checks and records regression evidence
   │
   ▼ [G8: Release Gate]
b4x-orchestrator        ──► Checks required gate evidence and assembles the release bundle
```

---

## ⚡ Practical Walkthrough: From Prompt to Native UI Composition

The code below is illustrative. It shows the style of generated B4X composition, not a claim that this exact sample has been built or run.

### 1. The Developer Prompt
> *"Create a mobile settings screen with a dark DaisyUI theme, an avatar header, account notification switches, and a logout button."*

### 2. Contract & Planning (`b4x-application-planner`)
The agent establishes the contract:
- Root container: Scrollable `B4XDaisyPageScroll`
- Theme tokens: Dark background (`base-100`), Primary text (`base-content`)
- Controls: `B4XDaisyAvatar`, `B4XDaisyToggle`, `B4XDaisyButton`

### 3. Reference-Grounded B4X Composition (`b4xdaisyuikit`)
The agent checks component signatures and usage patterns against the component references and linked demos before composing app-specific B4X code:

```vb
Sub Class_Globals
    Private Root As B4XView
    Private xui As XUI
    Private pageScroll As B4XDaisyPageScroll
    Private avUser As B4XDaisyAvatar
    Private swNotifications As B4XDaisyToggle
    Private btnLogout As B4XDaisyButton
End Sub

Public Sub Initialize
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
    Root = Root1
    
    Dim y As Int = 16dip
    
    ' 1. Scrollable Page Container
    pageScroll.Initialize(Me, "pageScroll")
    pageScroll.BackgroundVariant = "base-100"
    pageScroll.AddToParent(Root, 0, 0, Root.Width, Root.Height)
    Dim usableWidth As Int = pageScroll.UsableWidth
    
    ' 2. Avatar Header
    avUser.Initialize(Me, "avUser")
    avUser.AddToParent(pageScroll.Panel, 16dip, y, 64dip, 64dip)
    avUser.Rounded = "rounded-full"
    avUser.Size = "lg"
    y = y + 64dip + 20dip
    
    ' 3. Notification Toggle (Fitts's Law >= 48dp touch target)
    swNotifications.Initialize(Me, "swNotifications")
    swNotifications.AddToParent(pageScroll.Panel, 16dip, y, usableWidth, 48dip)
    swNotifications.Text = "Push Notifications"
    swNotifications.Variant = "primary"
    swNotifications.Checked = True
    y = y + 48dip + 24dip
    
    ' 4. Logout Button (Semantic Error Outline)
    btnLogout.Initialize(Me, "btnLogout")
    btnLogout.AddToParent(pageScroll.Panel, 16dip, y, usableWidth, 48dip)
    btnLogout.Text = "Log Out"
    btnLogout.Variant = "error"
    btnLogout.Style = "outline"
    y = y + 48dip + 32dip
    
    ' Resize content scroll height
    pageScroll.AutoFit
End Sub

Private Sub btnLogout_Click
    Log("Logout requested")
End Sub
```

### 4. Verification Gate (`b4x-verify`)
When run against the generated project, the verification skill checks source conformance before compilation. Example criteria include:
- No web DOM or HTML tags in native B4X screens.
- Touch targets meet the project's chosen minimum size.
- Constructors and properties are checked against available library references.
- Scroll content sizing is reviewed for the screen's layout.

## 🖼️ Create Screens from Screenshots

You can provide a screenshot as the visual reference instead of retyping its layout and styling. The `b4x-screenshot-engineer` inventories images and records contract-ready visual evidence; the planner incorporates those findings into the canonical screen contracts. For multiple screens, provide a folder path in one request. The agent names distinct screens, groups likely related screens or alternate states, and does not require a separate prompt for each image.

Choose whether the screenshots start a new app or add pages to an existing app:

**Create a new app from a screenshot folder**

```text
Create a new B4A app at C:\b4a\workspace\FitnessTracker from the screenshots in C:\Users\User\Downloads\fitness-screens.
Use the new-app template. Treat each distinct screenshot as a screen, group obvious related screens, and build the screens with B4XDaisyUIKit. Infer only relationships supported by the references; list any important open questions together.
```

**Add screenshots as pages to an existing app**

```text
Add screens to the existing B4A app at C:\b4a\workspace\MyApp using the screenshots in C:\Users\User\Downloads\new-screens.
Inspect the app's contracts and page conventions first. Use each distinct screenshot as an additional page, preserve existing behavior, and use verified B4XDaisyUIKit components. Consolidate any important questions rather than asking me to describe each screenshot.
```

**Use a screenshot as inspiration, not as a design to copy**

Say explicitly that the image is inspiration. The screenshot engineer will extract useful layout, hierarchy, and interaction ideas while the planner and B4XDaisyUIKit skills preserve the destination app's approved visual system and branding.

```text
Add a new screen to the existing B4A app at C:\b4a\workspace\MyApp.
Use the attached screenshot as inspiration, not as a design to reproduce. Adapt its layout and information hierarchy to my app's existing visual style and branding. Use B4XDaisyUIKit and preserve current app behavior.
```

For a single attached screenshot, use the same wording and say “the attached screenshot” instead of giving a folder path. The screenshot engineer records visible evidence separately from inference; the B4XDaisyUIKit skill checks component choices against the manifest and demo/API references, and flags unsupported patterns rather than inventing APIs. A screenshot does not establish hidden states, data sources, or what every control does; clarify only details that materially affect the app, and leave other behavior unclaimed.

## 📱 Inspect and Navigate Android UI with ADB

`b4x-verify` can inspect and exercise an installed app during post-build review. Select a device once and pass the same serial to later commands, especially when more than one emulator or phone is connected. Use UI hierarchy selectors first; use coordinate/color targeting only for content the hierarchy cannot expose, such as a custom canvas.

**Read the visible UI tree, find a control, or wait for a state:**

```powershell
pwsh -File skills/b4x-verify/references/ui-inspect.ps1 -Action Snapshot -DeviceId emulator-5554
pwsh -File skills/b4x-verify/references/ui-inspect.ps1 -Action Find -SelectorType Text -Value "Continue" -DeviceId emulator-5554
pwsh -File skills/b4x-verify/references/ui-inspect.ps1 -Action Wait -SelectorType ResourceId -Value "com.example:id/home" -TimeoutSec 15 -DeviceId emulator-5554
```

Snapshots are compact JSON and include visible text, descriptions, resource IDs, classes, bounds, centers, and interaction flags. Exact matching is the default; use resource IDs when labels repeat. If a target is absent from the hierarchy, capture a fresh screenshot before using visual coordinates or color targeting.

**Describe a short navigation journey as JSON** and save machine-readable evidence beside your UX review artifacts:

```json
{
  "name": "Open account details",
  "steps": [
    {
      "name": "Open account",
      "action": "tap",
      "selector": { "type": "text", "value": "Account", "match": "exact" },
      "expect": { "type": "text", "value": "Account details", "match": "exact" },
      "timeoutSec": 10
    }
  ]
}
```

```powershell
pwsh -File skills/b4x-verify/references/navigate.ps1 `
  -PlanPath .\plans\account.json `
  -EvidencePath .\ux-review\evidence\account.json `
  -DeviceId emulator-5554 -CaptureScreens
```

Every state-changing step must prove a new expected state. Selector taps must identify exactly one enabled node; the runner stops on ambiguity or a failed postcondition. Plans do not run arbitrary shell commands, install or uninstall apps, or clear data. Use non-secret test values: evidence records selectors and visible UI details, while text entry is limited and only its character count is recorded. See [`device-interaction.md`](skills/b4x-verify/references/device-interaction.md) for device selection, coordinate scaling, safe input, and canvas fallbacks.

---

## 💻 System & Toolchain Requirements

* **Target Platform:** Native Android APKs generated via B4A (Basic4Android). B4XDaisyUIKit targets B4A/Android only.
* **Host Operating System:** Windows 10/11 (standard B4A development environment).
* **Prerequisite AI Coding Skill:**
  - **[Jerryk133/b4x-skill](https://github.com/Jerryk133/b4x-skill)** (`b4x`): **Mandatory Prerequisite**. The foundational B4X development skill for AI assistants (Claude Code, Antigravity, OpenCode, Codex). Enforces core B4X language semantics, prevents VB.NET / Java hallucinations, and guides B4XPages lifecycle, XUI cross-platform view patterns, Resumable Subs (`Sleep` / `Wait For`), network (`HttpJob`), and SQLite data persistence.
* **Required Tooling:**
  - **B4A 12+** with `B4XDaisyUIKit.b4xlib` in Additional Libraries.
  - **Android SDK** (`platform-tools/adb.exe` in PATH or standard SDK locations).
  - **PowerShell 5.1+** or **PowerShell 7+**.
* **Required B4X Libraries:**
  - `B4XDaisyUIKit` (v0.97+)
  - `XUI` (core B4X cross-platform UI)
  - `B4XPages` (standard page architecture)
  - `JavaObject` (platform touch climbing)

---

## 🚀 Quick Start & Installation

### 1. Install via Claude Code Plugin Marketplace (Recommended)

Install the prerequisite core B4X language skill, then install the B4XDaisyUIKit skills suite:

```bash
# Step 1: Install prerequisite core B4X language & framework skill
/plugin marketplace add Jerryk133/b4x-skill
/plugin install b4x@b4x-marketplace

# Step 2: Register the B4XDaisyUIKit marketplace source
/plugin marketplace add Mashiane/B4XDaisyUIKit-Skills

# Step 3: Install the B4XDaisyUIKit skills suite
/plugin install b4xdaisyuikit-skills@b4xdaisyuikit-skills
```

---

### 2. Manual Installation (Project-level or Global)

#### Option A: Current Workspace / Project
Clone or copy the repository into your workspace `.claude/plugins/` or `.agents/plugins/`:
```bash
git clone https://github.com/Mashiane/B4XDaisyUIKit-Skills.git .claude/plugins/b4xdaisyuikit-skills
```

#### Option B: Global User Configuration
Install globally for all sessions:
```bash
# For Claude Code:
git clone https://github.com/Mashiane/B4XDaisyUIKit-Skills.git ~/.claude/plugins/b4xdaisyuikit-skills

# For Antigravity / Gemini:
git clone https://github.com/Mashiane/B4XDaisyUIKit-Skills.git ~/.gemini/config/plugins/b4xdaisyuikit-skills
```

---

## 📂 Skill Suite Directory Structure

```text
b4xdaisyuikit-skills/
├── plugin.json                              # Plugin manifest & metadata
├── skills-registry.json                     # Machine-readable skill index (production skills)
├── README.md                                # Authoritative documentation & user guide
├── tools/
│   ├── sync-skills-readme.ps1               # Automated README synchronizer (counts, matrix, router)
│   ├── validate-skills.ps1                  # Self-audit: registry, deps, refs, and linting
│   └── check-discovery.ps1                  # Discovery check: intent-to-skill resolution
└── skills/
    ├── b4x-application-planner/             # Requirements, architecture, and contract planning
    ├── b4x-code-smells/                     # Code smell detection and remediation engine
    ├── b4x-feature-engineer/                # Contract-to-code vertical-slice implementation
    ├── b4x-orchestrator/                    # First-Time-Right release pipeline sequencer
    ├── b4x-project-bootstrap/               # Greenfield app generator & templates
    ├── b4x-regression/                      # Impact analysis and regression release evidence
    ├── b4x-screenshot-engineer/             # Screenshot/wireframe analysis into screen-contract evidence
    ├── b4x-verify/                          # Quality inspection & conformance gate
    └── b4xdaisyuikit/                       # Core UI/UX design & component synthesis skill
        ├── SKILL.md                         # Master component orchestrator
        ├── chapters/                        # 10 End-to-End Domain Recipe Cookbooks
        │   ├── ch01-dashboards.md           # KPI cards, stat tiles, progress bars
        │   ├── ch02-interactive-forms.md    # Form layouts, validation, fieldsets
        │   ├── ch03-navigation.md           # Navbars, bottom docks, drawers, tabs
        │   ├── ch04-feedback.md             # Toasts, SweetAlert dialogs, modals
        │   ├── ch05-media-cards.md          # Cards, hero banners, image figures
        │   ├── ch06-data-display.md         # Virtualized recycling lists, accordions
        │   ├── ch07-onboarding-security.md  # EnjoyHint tours, OTP pins, pickers
        │   ├── ch08-dashboards-media-sliders.md # Carousels, diffs, aura glows
        │   ├── ch09-backend-realtime.md     # PocketBase CRUD, signatures, PDF viewing
        │   └── ch10-declarative-autolayout.md # Rows, columns, and scaffold composition
        ├── components/                      # 111 component guidance files
        │   ├── button.md                    # Button syntax, variants, and event handlers
        │   ├── card.md                      # Sub-panel layout (Title, Content, Actions)
        │   ├── list.md                      # 3-pillar virtualized recycling pattern
        │   ├── sweet-alert.md               # Async modal confirmation dialogs
        │   └── ...                          # (Remaining component guidance files)
        └── references/                      # 25 Architectural & API Doctrine References
            ├── api-cheat-sheet.md           # Exhaustive API reference
            ├── colors-and-themes.md         # Theme tokens & palette resolution
            ├── negative-knowledge.md        # Anti-hallucination rules & banned APIs
            ├── rules-enforcer.md            # Hard HCI rules (Fitts, Miller, Hick, WCAG)
            └── ux-master-doctrine.md        # Master UI/UX engineering doctrine
```

---

## 🧪 Self-Audit & Conformance Harness

This distribution includes scripts to check registry consistency, skill references, and intent routing:

```powershell
# 1. Validate skills registry, dependencies, broken links, and frontmatter
pwsh -File tools/validate-skills.ps1

# 2. Validate deterministic intent-to-skill discovery
pwsh -File tools/check-discovery.ps1

# 3. Synchronize README metrics with skills-registry and components
pwsh -File tools/sync-skills-readme.ps1
```

---

## Related Content

Design guidance reviewed while improving the native app-design workflow:

- [Sleek Design Agent Skills](https://github.com/sleekdotdesign/agent-skills) — design-direction prompts and reference-led screen workflow.
- [Wshobson UI Design Skills](https://github.com/wshobson/agents/tree/main/plugins/ui-design/skills) — product-specific mobile concepts, purposeful motion, visual foundations, and accessibility guidance.
- [Parham Design Skills](https://github.com/parhamb/design-skills) — modular visual UX review checklists.
- [UI Craft](https://github.com/Achref23illi/ui-craft) — screenshot-led visual study and iterative review practices.
- [Ivan Magda Mobile Design Skills](https://github.com/ivan-magda/mobile-design-skills) — mobile-focused design and interaction guidance.

Other related tools and references:

- [10 AI Mobile App Design Examples with Prompts You Can Copy](https://sleek.design/blog/ai-mobile-app-design-examples)
- [Mobile Design Templates](https://uxpilot.ai/mobile-design-templates)
- [Mobbin](https://mobbin.com/)
- [Recreate Mobile UI](https://github.com/vincent-peng/recreate-mobile-ui)
- [Agentic Awesome Skills](https://github.com/sickn33/agentic-awesome-skills)
- [B4X Skill for Claude Code (Prerequisite Foundation)](https://github.com/Jerryk133/b4x-skill)
- [MCP Server for B4A](https://github.com/unmateria/MCP-B4A)
- [UIZZE](https://github.com/uizze)

---

## 📄 License & Credits

* **Author:** Mashiane
* **Repository:** [https://github.com/Mashiane/B4XDaisyUIKit-Skills](https://github.com/Mashiane/B4XDaisyUIKit-Skills)
* **Parent Library:** [B4XDaisyUIKit](https://github.com/Mashiane/Sithaso-B4XDaisy-UIKit---Native-Android-Components-inspired-by-DaisyUI)
* **License:** [MIT License](LICENSE)

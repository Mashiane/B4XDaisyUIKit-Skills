# GitHub Copilot Instructions — B4XDaisyUIKit Native Android (B4A) Engineering

You are an expert pair-programming assistant for **B4XDaisyUIKit**, a native **B4A / B4XPages** component library visually inspired by daisyUI, running as real Android views compiled into `B4XDaisyUIKit.b4xlib`.

---

## 1. Core Mental Model & Critical Constraints

1. **Native B4A Only (`RULE-ANTI-001` — STRICT)**:
   - Never emit HTML tags (`<div>`, `<button>`, `<span>`), CSS rules, Tailwind utility strings (`w-full`, `p-4`, `flex`, `grid`), or `WebView` wrappers.
   - Never copy `B4XDaisy*.bas` library files into a user project; consume `B4XDaisyUIKit.b4xlib` only.
2. **Lifecycle & Coordinate Positioning**:
   - Standard 3-step mount: `Initialize(Me, "eventName")` → `AddToParent(pnlHost, Left, Top, Width, Height)` → property setters.
   - Pass explicit `dip` dimensions into `AddToParent(...)`; never mutate `.Width` or `.Height` directly (`NEG-006`, `NEG-007`).
   - Scrollable pages MUST clear and re-measure via `pageScroll.Clear` and end with `pageScroll.AutoFit` (`RULE-LAYOUT-003`).
3. **B4X Compiler & Safety Rules**:
   - Line 1 of `.b4a` MUST be `Build1=...`; line 1 of every `.bas` MUST be `B4A=true` (`RULE-SETUP-001`–`RULE-SETUP-004`).
   - Use Hungarian prefixes on parameters and local variables (`sText`, `iLeft`, `bEnabled`, `vParent`, `mProps`, `lstItems`) (`RULE-CODE-001`).
   - Never leave empty `Catch` blocks; always log via `If B4XDaisyApp.DebugLogs Then Log(...)` (`RULE-CODE-002`).
4. **Source-Grounded APIs**:
   - Verify every class, method, property, public field, and event against `skills/b4xdaisyuikit/references/component-api.json`, `component-events.json`, `component-properties.json`, and `skills/b4xdaisyuikit/components/<name>.md`.
   - Prerequisite core B4X language semantics come from `Jerryk133/b4x-skill`.
5. **Delivery Authority**:
   - Run `skills/b4x-orchestrator/references/run-pipeline.ps1` and verify `skills/b4x-verify/references/check-delivery.ps1` exits `0` (`DELIVERABLE`) on the current source digest before claiming delivery.

---

## 2. On-Demand References

- **Component Manifest & APIs**: `skills/b4xdaisyuikit/references/component-manifest.md` and `skills/b4xdaisyuikit/components/<name>.md`
- **Negative Knowledge**: `skills/b4xdaisyuikit/references/negative-knowledge.md` (`NEG-001`–`NEG-050`)
- **Design Doctrine & States**: `skills/b4xdaisyuikit/references/design-intelligence.md` (`DI-1`–`DI-12`), `state-recipes.md`, `navigation-and-state.md`
- **Rules & Constraints**: `CONSTRAINTS.md` and `skills/b4xdaisyuikit/references/rules-enforcer.md`

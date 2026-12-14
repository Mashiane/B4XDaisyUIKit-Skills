---
name: navigation-and-state
description: B4XPages navigation, drawer/dock/sheet overlays, Back-key behavior, and state ownership by lifetime for B4XDaisyUIKit Android apps.
---

# Navigation and State Doctrine (Native Android / B4XPages)

Use this with [state-recipes.md](state-recipes.md) and [layout-patterns.md](layout-patterns.md) when adding pages, bottom docks, drawers, sheets, or multi-step flows.

## 1. Choose Presentation by Task Shape

| Task shape | Native B4XDaisyUIKit Presentation | Back key / dismiss behavior |
|---|---|---|
| Peer top-level destinations | `B4XDaisyDock` + `B4XPages.ShowPage` | Switch peer or exit cleanly from home root |
| Drill-down detail screen | Child `B4XPage` with `B4XDaisyNavbar` back button | `B4XPages.ClosePage(Me)` returns to parent |
| Side navigation across app sections | `B4XDaisyDrawer` + `B4XDaisyMenu` | Closes open drawer before leaving page |
| Short contextual picker / filter | `B4XDaisySheetModal` (`Present` / `Dismiss`) | Dismisses sheet overlay |
| Destructive confirmation / alert | `B4XDaisyModal` or `B4XDaisySweetAlert` | Cancels action without mutating data |

## 2. B4XPages & Hardware Back Rules

- **Auth / onboarding one-way doors**: use `B4XPages.ShowPageAndRemovePreviousPages(...)` after login or completed onboarding so Back never returns to the login form.
- **Transient overlays intercept Back first**: if `B4XDaisyDrawer` or `B4XDaisySheetModal` is open in `B4XPage_CloseRequest`, close the overlay and return `False` before popping the page.
- **Preserve scroll & form state cleanly**: keep page-local view references in `Class_Globals`; re-layout on `B4XPage_Resize` via `pageScroll.Base_Resize` + `RenderPage` without resetting user-entered state unless `ShowPage` is explicitly re-initializing.
- **No direct child sizing**: keep `B4XDaisyNavbar.BringToFront` after `pageScroll` content rendering (`RULE-INTERACT-001`) so top chrome never slips behind scrolled views.

## 3. State Ownership by Lifetime

| State | Owner | Survives page close / process restart? |
|---|---|---|
| Persisted domain records / session tokens | SQLite / `KeyValueStore` / `B4XMainPage` service | Yes (persisted / app-scoped) |
| Active tab, selected filter, open sheet, unsaved draft | Owning `B4XPage` `Class_Globals` | Page lifetime only (unless explicitly saved) |
| Ephemeral button loading / toast feedback | Local sub / `B4XDaisyToast` | Transient only |

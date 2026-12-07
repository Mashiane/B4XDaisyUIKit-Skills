---
name: daisyui-parity-benchmark
description: Formal parity benchmark & blindspot audit of B4XDaisyUIKit native Android components against official upstream daisyUI v5 catalog.
---

# daisyUI v5 Parity Benchmark & Blindspots — Native Edition

> **Generated:** 2026-12-02 13:50:00 UTC  
> **Mapped Coverage:** **68 / 68 components (100.0%)** (**53** exact 1:1 native widgets (77.9%), **15** composition/adapter mappings).  
> **Native Catalog:** 107 custom view classes, 1,591 properties, 58 content defaults audited.

---

## 1. Executive Summary

This benchmark compares upstream **daisyUI v5** official specifications against **B4XDaisyUIKit** native Android custom views.

Unlike web frameworks that emit HTML strings and CSS classes, B4XDaisyUIKit converts daisyUI semantics into 100% native Android views (`android.view.View` / `B4XView`). The benchmark evaluates:
1. **Component Parity**: Does a native custom view exist for each official daisyUI component?
2. **Variant & Modifier Parity**: Are color variants (`primary`, `secondary`, `accent`), styles (`solid`, `soft`, `outline`, `dash`, `ghost`), and sizes supported?
3. **Default Property Blindspots**: Which native properties default to placeholder strings or disabled features, requiring explicit developer override?

---

## 2. Parity Scorecard Matrix

| daisyUI Component | Native B4XDaisy Class | Parity Status | Variant Support | Blindspot Traps |
| :--- | :--- | :---: | :---: | :--- |
| `accordion` | `B4XDaisyAccordion` | **EXACT** | Shape | None (Clean) |
| `alert` | `B4XDaisyAlert` | **EXACT** | Color, Size, Shape | `Text = "12 unread messages. Tap to see."` |
| `aura` | `B4XDaisyAura` | **EXACT** | Color, Size, Shape | None (Clean) |
| `avatar` | `B4XDaisyAvatar` | **EXACT** | Color, Size, Shape | `TextSize = "text-sm"` |
| `badge` | `B4XDaisyBadge` | **EXACT** | Color, Size, Shape | `Text = "Badge"` |
| `breadcrumbs` | `B4XDaisyBreadcrumbs` | **EXACT** | Standard | `TextSize = "text-sm"` |
| `button` | `B4XDaisyButton` | **EXACT** | Color, Size, Shape | `Text = "Button"` |
| `calendar` | `B4XDaisyPicker` | **COMPOSITION** | Shape | None (Clean) |
| `card` | `B4XDaisyCard` | **EXACT** | Color, Size, Shape | `Title = "Card Title"` |
| `carousel` | `B4XDaisyCarousel` | **EXACT** | Size, Shape | None (Clean) |
| `chat` | `B4XDaisyChat` | **EXACT** | Size | None (Clean) |
| `checkbox` | `B4XDaisyCheckbox` | **EXACT** | Color, Size | None (Clean) |
| `collapse` | `B4XDaisyCollapse` | **EXACT** | Color, Size, Shape | `TitleText = "Click to expand"` |
| `countdown` | `B4XDaisyCountdown` | **EXACT** | Color, Shape | None (Clean) |
| `diff` | `B4XDaisyDiff` | **EXACT** | Color, Size, Shape | `Text1 = "DAISY"` |
| `divider` | `B4XDaisyDivider` | **EXACT** | Color, Size | `TextSize = "text-sm"` |
| `dock` | `B4XDaisyDock` | **EXACT** | Size, Shape | None (Clean) |
| `drawer` | `B4XDaisyDrawer` | **EXACT** | Shape | None (Clean) |
| `dropdown` | `B4XDaisyDropdown` | **EXACT** | Standard | None (Clean) |
| `fab` | `B4XDaisyFab` | **EXACT** | Standard | `TriggerText = "F"` |
| `fieldset` | `B4XDaisyFieldset` | **EXACT** | Color, Shape | None (Clean) |
| `file-input` | `B4XDaisyFileInput` | **EXACT** | Color, Size | `ButtonText = "Choose file"` |
| `filter` | `B4XDaisyFilter` | **EXACT** | Color, Size, Shape | `ResetText = "x"` |
| `footer` | `B4XDaisyDivision` | **COMPOSITION** | Color, Size, Shape | `TextSize = "text-sm"` |
| `hero` | `B4XDaisyHero` | **EXACT** | Color, Size, Shape | `ContentAlignment = "center"` |
| `hover-3d` | `B4XDaisyHover3d` | **EXACT** | Color, Size, Shape | `ContentType = "custom"` |
| `hover-gallery` | `B4XDaisyCarousel` | **COMPOSITION** | Size, Shape | None (Clean) |
| `indicator` | `B4XDaisyIndicator` | **EXACT** | Color, Size, Shape | None (Clean) |
| `input` | `B4XDaisyInput` | **EXACT** | Color, Size | `Placeholder = "Type here"` |
| `join` | `B4XDaisyRow` | **EXACT** | Standard | None (Clean) |
| `kbd` | `B4XDaisyKbd` | **EXACT** | Size, Shape | `Text = "K"` |
| `label` | `B4XDaisyText` | **COMPOSITION** | Color, Size, Shape | `TextSize = "text-sm"` |
| `link` | `B4XDaisyText` | **COMPOSITION** | Color, Size, Shape | `TextSize = "text-sm"` |
| `list` | `B4XDaisyMenu` | **COMPOSITION** | Size, Shape | None (Clean) |
| `loading` | `B4XDaisyLoading` | **EXACT** | Color, Size | None (Clean) |
| `mask` | `B4XDaisyAvatar` | **COMPOSITION** | Color, Size, Shape | `TextSize = "text-sm"` |
| `megamenu` | `B4XDaisyMenu` | **COMPOSITION** | Size, Shape | None (Clean) |
| `menu` | `B4XDaisyMenu` | **EXACT** | Size, Shape | None (Clean) |
| `mockup-browser` | `B4XDaisyWindow` | **COMPOSITION** | Size, Shape | `ContentPadding = "p-4"` |
| `mockup-code` | `B4XDaisyText` | **COMPOSITION** | Color, Size, Shape | `TextSize = "text-sm"` |
| `mockup-phone` | `B4XDaisyWindow` | **COMPOSITION** | Size, Shape | `ContentPadding = "p-4"` |
| `mockup-window` | `B4XDaisyWindow` | **EXACT** | Size, Shape | `ContentPadding = "p-4"` |
| `modal` | `B4XDaisyModal` | **EXACT** | Size, Shape | `Title = "Modal Title"` |
| `navbar` | `B4XDaisyNavbar` | **EXACT** | Color, Size, Shape | `TitlePosition = "start"` |
| `otp` | `B4XDaisyOTP` | **EXACT** | Color, Size | None (Clean) |
| `pagination` | `B4XDaisyPagination` | **EXACT** | Color, Size, Shape | `PrevText = "chevron-left-solid.svg"` |
| `progress` | `B4XDaisyProgress` | **EXACT** | Color, Size | None (Clean) |
| `radial-progress` | `B4XDaisyRadialProgress` | **EXACT** | Color, Size | None (Clean) |
| `radio` | `B4XDaisyRadio` | **EXACT** | Color, Size | None (Clean) |
| `range` | `B4XDaisyRange` | **EXACT** | Color, Size | None (Clean) |
| `rating` | `B4XDaisyRating` | **EXACT** | Color, Size | None (Clean) |
| `select` | `B4XDaisySelect` | **EXACT** | Color, Size | `Placeholder = "Pick an option"` |
| `skeleton` | `B4XDaisyDivision` | **COMPOSITION** | Color, Size, Shape | `TextSize = "text-sm"` |
| `stack` | `B4XDaisyStack` | **EXACT** | Size, Shape | None (Clean) |
| `stat` | `B4XDaisyStat` | **EXACT** | Size, Shape | None (Clean) |
| `status` | `B4XDaisyStatus` | **EXACT** | Color, Size | None (Clean) |
| `steps` | `B4XDaisySteps` | **EXACT** | Size | None (Clean) |
| `swap` | `B4XDaisySwap` | **EXACT** | Size | `OnText = "ON"` |
| `tab` | `B4XDaisyTab` | **EXACT** | Color, Size | None (Clean) |
| `table` | `B4XDaisyList` | **COMPOSITION** | Size, Shape | None (Clean) |
| `text-rotate` | `B4XDaisyTextRotate` | **EXACT** | Color | None (Clean) |
| `textarea` | `B4XDaisyInput` | **COMPOSITION** | Color, Size | `Placeholder = "Type here"` |
| `theme-controller` | `B4XDaisyVariants` | **EXACT** | Standard | None (Clean) |
| `timeline` | `B4XDaisyTimeline` | **EXACT** | Standard | `TextSize = "text-xs"` |
| `toast` | `B4XDaisyToast` | **EXACT** | Standard | None (Clean) |
| `toggle` | `B4XDaisyToggle` | **EXACT** | Color, Size | None (Clean) |
| `tooltip` | `B4XDaisyTooltip` | **EXACT** | Color | `Message = "Tooltip message"` |
| `validator` | `B4XDaisyInput` | **COMPOSITION** | Color, Size | `Placeholder = "Type here"` |

---

## 3. The Top Blindspot Traps in Native Composition

When an agent or developer initializes a component via `.Initialize` and `.AddToParent`, unset properties fall back to `#DesignerProperty` defaults. The key blindspots to remember:

1. **Silent Dummy Text**: `B4XDaisyAlert` defaults to `"12 unread messages. Tap to see."`; `B4XDaisyButton` defaults to `"Button"`; `B4XDaisyCard` defaults to `"Card Title"`.
2. **Hidden Feature Flags**: Features like `Avatar.ShowOnline`, `Badge.Toggle`, `Button.Wide`, and `Carousel.AutoPlay` default to `False`.
3. **Scroll Sizing Trap**: `B4XDaisyPageScroll` has an initial panel height of 0; `pageScroll.AutoFit` MUST be called after all views are mounted (`RULE-LAYOUT-003`).

See [component-default-traps.md](component-default-traps.md) for the full 58-property catalog and overrides.
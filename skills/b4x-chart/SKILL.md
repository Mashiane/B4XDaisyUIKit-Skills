---
name: b4x-chart
description: Thin routing skill for native Android charting in B4A/B4XPages. Routes chart rendering to SithasoMPACharts while keeping surrounding native cards, legends, and theme integration grounded in B4XDaisyUIKit and b4x-verify.
metadata:
  category: domain
  triggers: chart, charts, charting, line chart, bar chart, pie chart, donut chart, data visualization, SithasoMPACharts, SithasoMPACharts-Skills
---

# B4X Chart — Routing & Integration Wrapper

`B4XDaisyUIKit` does not ship a native standalone charting widget inside the 107 library classes; **do not invent** `B4XDaisyChart` or `B4XDaisyWebChart` APIs (`NEG-013`).

## Required Routing

1. **Chart rendering (`SithasoMPACharts`)**: Delegate chart series setup, axis configuration, datasets, and chart methods to **`SithasoMPACharts`** and **`SithasoMPACharts-Skills`** (External prerequisite). If `SithasoMPACharts` / `SithasoMPACharts-Skills` is not active or registered in the project, stop at G0 and request/verify the dependency rather than fabricating chart calls or replacing real analytical charts with `B4XDaisyStat`.
2. **Surrounding native screen (`b4xdaisyuikit`)**: Wrap charts inside native `B4XDaisyCard` / `B4XDaisyPageScroll` / `B4XDaisyScaffold` containers, match palette tokens via `B4XDaisyVariants` (`colors-and-themes.md`), and obey `design-quality-playbook.md` chart-to-legend proximity rules (~8–16dip gap; flag `>= 24dip` floating legend gaps).
3. **Verification (`b4x-verify`)**: Run `pre-scan.ps1` and `verify-conformance.ps1` before build and verify rendered chart + legend proximity on device during G6.

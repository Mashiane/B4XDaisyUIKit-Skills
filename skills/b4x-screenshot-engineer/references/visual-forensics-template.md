# Visual Forensics Output Template

Hand off structured findings directly into the canonical planner contract (`Design Reference`, `Visual Direction`, `Information Hierarchy`, `Actions / Events`, `Visual Review Criteria`) without inventing unverified `B4XDaisy*` APIs.

```markdown
## 1. Visual Intake Classification
- **Source artifact / path**: `<file or attached image>`
- **Intent mode**: `faithful-target` | `inspiration` | `current-evidence`
- **Destination**: `new-app` | `new-screen` | `modify-existing-screen`

## 2. Visible Element Census (Observed Only)
| Region | Observed Element / Label | Scroll Implied? | Confidence |
|---|---|---|---|
| Top bar | ... | No | High |
| Body | ... | Yes / No | High / Medium |
| Bottom bar | ... | No | High |

## 3. Information Hierarchy & Visual Direction
- **Primary focal point**: <observed hero / main list / KPI>
- **Density & spacing feel**: <compact / comfortable / spacious — relative only>
- **Surface & contrast cues**: <card elevation, background tint, emphasis hierarchy>
- **Gaps / unobservable details**: <hidden states, collapsed panels, unknown dip values, missing assets>

## 4. Inferred Interactions & Candidate Capabilities
- `<Control / region>`: inferred action `<navigation / filter / modal>` — *requires planner confirmation*
- Map to candidate patterns via `b4xdaisyuikit/references/intent-to-component.md` (do **not** assert `B4XDaisy*` member names here).

## 5. Visual Review Criteria (for G6 Comparison)
- Preserve observed hierarchy and control count (do not invent extra bottom tabs or chrome).
- Verify 48dp touch targets and IME flow separately at build/runtime (`build-watch.ps1`, `verify-ime-forms.ps1`).
```

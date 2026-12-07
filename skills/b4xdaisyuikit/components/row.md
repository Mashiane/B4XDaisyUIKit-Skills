# row (`B4XDaisyRow`)

Declarative horizontal auto-layout container for B4X (B4A Android) backed by a native Android horizontal `LinearLayout` with flex weight support.

## 1. Overview
- **Class**: `B4XDaisyRow`
- **Lifecycle Type**: `Declarative / Standard`
- **Library Source** *(read-only reference — never add to user project)*: [`B4XDaisyRow.bas`](https://github.com/Mashiane/Sithaso-B4XDaisy-UIKit---Native-Android-Components-inspired-by-DaisyUI/blob/main/B4XDaisyUIKit/B4XDaisyRow.bas)
- **Demo Reference**: B4XPageDeclarativeDemo.bas, B4XPageFlexLayoutDemo.bas
- **Web DaisyUI Mapping**: `.flex-row` / `.join` -> `B4XDaisyRow`

## 2. Verified B4X Syntax & Recipe

```b4x
Dim rowActions As B4XDaisyRow
rowActions.Initialize(Me, "rowActions")
rowActions.Spacing = 12dip

Dim btnSave As B4XDaisyButton
btnSave.Initialize(Me, "btnSave")
btnSave.Text = "Save"
btnSave.Variant = "primary"
btnSave.FlexFill = True
rowActions.AddWithWeight(btnSave, 1.0)

Dim btnCancel As B4XDaisyButton
btnCancel.Initialize(Me, "btnCancel")
btnCancel.Text = "Cancel"
btnCancel.Variant = "secondary"
btnCancel.FlexFill = True
rowActions.AddWithWeight(btnCancel, 1.0)

col.Add(rowActions)
```

## 3. Native Composition Rules & Gotchas
- Use `row.AddWithWeight(oChild, fWeight)` for proportional equal-width or weighted columns, and set `.FlexFill = True` on buttons that should fill their allocated share.
- Use `row.Add(oChild)` or `row.AddWithDimensions(oChild, iWidthDip, iHeightDip)` for fixed-size items.
- Do NOT use `B4XDaisyGrid`, `B4XDaisyFlexLayout`, or `B4XDaisyFlexPanel` as page layout containers. Use `B4XDaisyRow` inside `B4XDaisyColumn` / `B4XDaisyScaffold` or explicit width math inside `B4XDaisyPageScroll`.

## 4. Designer Properties
| Key | Display Name | Type | Default | Allowed Values |
| :--- | :--- | :--- | :--- | :--- |
| `Spacing` | Item Spacing | `Int` | 12 |  |
| `PaddingLeft` | Padding Left | `Int` | 0 |  |
| `PaddingTop` | Padding Top | `Int` | 0 |  |
| `PaddingRight` | Padding Right | `Int` | 0 |  |
| `PaddingBottom` | Padding Bottom | `Int` | 0 |  |
| `HorizontalAlignment` | Horizontal Alignment | `String` | Start | Start|Center|End |
| `VerticalAlignment` | Vertical Alignment | `String` | Center | Top|Center|Bottom |
| `BackgroundColor` | Background Color | `Color` | 0x00000000 |  |
| `WeightSum` | Weight Sum | `Float` | -1 |  |

## 5. Declared Events
- `Click`
- `LongClick`

## 6. Public Methods & APIs
- `getRowHeight As Int`
- `setStaging(Host As B4XView)`
- `getStaging As B4XView`
- `Initialize(Callback As Object, EventName As String)`
- `DesignerCreateView(Base As Object, lblText As Label, Props As Map)`
- `AddToParent(Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)`
- `Add(Child As Object)`
- `AddWithWeight(Child As Object, Weight As Float)`
- `AddWithDimensions(Child As Object, WidthDip As Int, HeightDip As Int)`
- `AddWithMargins(Child As Object, LeftDip As Int, TopDip As Int, RightDip As Int, BottomDip As Int)`
- `AddSpacer(Width As Int) As View`
- `AddFlexSpacer(Weight As Float) As View`
- `AddDivider As B4XDaisyDivider`
- `Clear`
- `RemoveChild(Child As Object)`
- `Reflow(AvailWidth As Int) As Int`
- `setSpacing(SpacingDip As Int)`
- `getSpacing As Int`
- `SetPadding(LeftDip As Int, TopDip As Int, RightDip As Int, BottomDip As Int)`
- `setHorizontalAlignment(Align As String)`
- `getHorizontalAlignment As String`
- `setVerticalAlignment(Align As String)`
- `getVerticalAlignment As String`
- `setWeightSum(Weight As Float)`
- `getWeightSum As Float`
- `setBackgroundColor(Color As Int)`
- `getBackgroundColor As Int`
- `getTag As Object`
- `setTag(Tag As Object)`
- `getNativeLayout As JavaObject`
- `getChildCount As Int`

## 7. Public Fields
- `mBase As B4XView`


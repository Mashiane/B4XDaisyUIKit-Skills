# column (`B4XDaisyColumn`)

Declarative vertical auto-layout container for B4X (B4A Android) backed by a native Android vertical `LinearLayout`.

## 1. Overview
- **Class**: `B4XDaisyColumn`
- **Lifecycle Type**: `Declarative / Standard`
- **Library Source** *(read-only reference — never add to user project)*: [`B4XDaisyColumn.bas`](https://github.com/Mashiane/Sithaso-B4XDaisy-UIKit---Native-Android-Components-inspired-by-DaisyUI/blob/main/B4XDaisyUIKit/B4XDaisyColumn.bas)
- **Demo Reference**: B4XPageDeclarativeDemo.bas, B4XPageFlexLayoutDemo.bas
- **Web DaisyUI Mapping**: `.flex-col` -> `B4XDaisyColumn`

## 2. Verified B4X Syntax & Recipe

```b4x
' Inside B4XDaisyScaffold (zero-coordinate auto-layout):
Dim col As B4XDaisyColumn = scaffold.BodyColumn
col.Spacing = 12dip

Dim inpName As B4XDaisyInput
inpName.Initialize(Me, "inpName")
inpName.LabelAbove = "Full Name"
inpName.Placeholder = "Jane Doe"
col.Add(inpName)

Dim btnSave As B4XDaisyButton
btnSave.Initialize(Me, "btnSave")
btnSave.Text = "Save"
btnSave.Variant = "primary"
btnSave.FlexFill = True
col.Add(btnSave)
```

## 3. Native Composition Rules & Gotchas
- Prefer `scaffold.BodyColumn` inside `B4XDaisyScaffold` for screen bodies, or mount standalone `B4XDaisyColumn` with `.AddToParent(vParent, iLeft, iTop, iWidth, iHeight)`.
- Use `col.Add(child)` for automatic vertical stacking, `col.AddSpacer(iHeight)` / `col.AddFlexSpacer(fWeight)` for spacing, and `col.AddDivider(sText)` for section dividers.
- Call `col.Reflow(iAvailWidth)` if resizing standalone columns outside `B4XDaisyScaffold`.

## 4. Designer Properties
| Key | Display Name | Type | Default | Allowed Values |
| :--- | :--- | :--- | :--- | :--- |
| `Spacing` | Item Spacing | `Int` | 12 |  |
| `PaddingLeft` | Padding Left | `Int` | 0 |  |
| `PaddingTop` | Padding Top | `Int` | 0 |  |
| `PaddingRight` | Padding Right | `Int` | 0 |  |
| `PaddingBottom` | Padding Bottom | `Int` | 0 |  |
| `HorizontalAlignment` | Horizontal Alignment | `String` | Start | Start|Center|End |
| `VerticalAlignment` | Vertical Alignment | `String` | Top | Top|Center|Bottom |
| `BackgroundColor` | Background Color | `Color` | 0x00000000 |  |

## 5. Declared Events
- `Click`
- `LongClick`

## 6. Public Methods & APIs
- `Initialize(Callback As Object, EventName As String)`
- `DesignerCreateView(Base As Object, lblText As Label, Props As Map)`
- `AddToParent(Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)`
- `setStaging(Host As B4XView)`
- `getStaging As B4XView`
- `Add(Child As Object)`
- `AddWrap(Child As Object)`
- `AddWithDimensions(Child As Object, WidthDip As Int, HeightDip As Int)`
- `AddWithMargins(Child As Object, LeftDip As Int, TopDip As Int, RightDip As Int, BottomDip As Int)`
- `AddSpacer(Height As Int) As View`
- `AddFlexSpacer(Weight As Float) As View`
- `AddDivider(Text As String) As B4XDaisyDivider`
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
- `setBackgroundColor(Color As Int)`
- `getBackgroundColor As Int`
- `getTag As Object`
- `setTag(Tag As Object)`
- `getNativeLayout As JavaObject`
- `getChildCount As Int`

## 7. Public Fields
- `mBase As B4XView`


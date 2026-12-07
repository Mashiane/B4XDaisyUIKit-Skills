# scaffold (`B4XDaisyScaffold`)

Declarative screen scaffold for B4X (B4A Android) coordinating pinned `B4XDaisyNavbar`, scrollable `B4XDaisyColumn` body, optional `B4XDaisyDock`, and optional `B4XDaisyFab`.

## 1. Overview
- **Class**: `B4XDaisyScaffold`
- **Lifecycle Type**: `Non-standard (Declarative Screen Root)`
- **Library Source** *(read-only reference — never add to user project)*: [`B4XDaisyScaffold.bas`](https://github.com/Mashiane/Sithaso-B4XDaisy-UIKit---Native-Android-Components-inspired-by-DaisyUI/blob/main/B4XDaisyUIKit/B4XDaisyScaffold.bas)
- **Demo Reference**: B4XPageDeclarativeDemo.bas, B4XPageFlexLayoutDemo.bas
- **Web DaisyUI Mapping**: Screen layout shell -> `B4XDaisyScaffold`

## 2. Verified B4X Syntax & Recipe

```b4x
scaffold.Initialize(Me, "scaffold")
scaffold.Create(Root)
scaffold.Title("Declarative Screen")
scaffold.Variant("primary")
scaffold.WithBackNavigation(True)
scaffold.PagePadding(16dip, 16dip, 16dip, 96dip)
scaffold.Spacing(14dip)

Dim col As B4XDaisyColumn = scaffold.BodyColumn
' Add controls via col.Add(...)
scaffold.Build
```

## 3. Native Composition Rules & Gotchas
- Call `scaffold.Create(Root)`, configure slots (`Title`, `Variant`, `WithBackNavigation`, `BottomDock`, `FAB`, `PagePadding`, `Spacing`), populate `scaffold.BodyColumn`, and finish with `scaffold.Build`.
- Forward `B4XPage_Resize(iWidth, iHeight)` to `scaffold.Resize(iWidth, iHeight)` and `IME_HeightChanged(iNewHeight, iOldHeight)` to `scaffold.IME_HeightChanged(iNewHeight, iOldHeight)`.

## 4. Designer Properties
| Key | Display Name | Type | Default | Allowed Values |
| :--- | :--- | :--- | :--- | :--- |
| `NavbarHeight` | Navbar Height | `Int` | 56 |  |
| `HasNavbar` | Has Navbar | `Boolean` | True |  |
| `Title` | Title | `String` | Title |  |
| `Variant` | Variant | `String` | base-100 | base-100|neutral|primary|secondary|accent|info|success|warning|error |
| `WithBackNavigation` | Back Navigation | `Boolean` | False |  |
| `BottomBarHeight` | Bottom Bar Height | `Int` | 64 |  |
| `HasBottomBar` | Has Bottom Bar | `Boolean` | False |  |
| `HasFab` | Has FAB | `Boolean` | False |  |
| `FabSize` | FAB Size | `Int` | 56 |  |
| `FabMargin` | FAB Margin | `Int` | 16 |  |
| `BodyPadding` | Body Padding | `Int` | 16 |  |
| `BodySpacing` | Body Spacing | `Int` | 12 |  |

## 5. Declared Events
- `Back (Tag As Object)`
- `FabClick (Tag As Object)`
- `DockClick (ItemId As String)`

## 6. Public Methods & APIs
- `Initialize(Callback As Object, EventName As String) As B4XDaisyScaffold`
- `DesignerCreateView(Base As Object, lblText As Label, Props As Map)`
- `Create(Parent As B4XView) As B4XDaisyScaffold`
- `AddToParent(Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int) As B4XDaisyScaffold`
- `getStage As B4XView`
- `Title(Title As String) As B4XDaisyScaffold`
- `Subtitle(Subtitle As String) As B4XDaisyScaffold`
- `Variant(Variant As String) As B4XDaisyScaffold`
- `WithBackNavigation(ShowBack As Boolean) As B4XDaisyScaffold`
- `NavbarHeight(HeightDip As Int) As B4XDaisyScaffold`
- `HasNavbar(Show As Boolean) As B4XDaisyScaffold`
- `TopBar(Bar As Object) As B4XDaisyScaffold`
- `getNavbar As B4XDaisyNavbar`
- `BottomBar(Bar As Object, HeightDip As Int) As B4XDaisyScaffold`
- `BottomDock(dock As B4XDaisyDock) As B4XDaisyScaffold`
- `BottomDockView(Bar As B4XView, Dock As Object, HeightDip As Int) As B4XDaisyScaffold`
- `BottomBarHeight(HeightDip As Int) As B4XDaisyScaffold`
- `HasBottomBar(Show As Boolean) As B4XDaisyScaffold`
- `getBodyColumn As B4XDaisyColumn`
- `Body(Content As Object) As B4XDaisyScaffold`
- `PagePadding(LeftDip As Int, TopDip As Int, RightDip As Int, BottomDip As Int) As B4XDaisyScaffold`
- `BodyPadding(PaddingDip As Int) As B4XDaisyScaffold`
- `Spacing(SpacingDip As Int) As B4XDaisyScaffold`
- `Clear`
- `getBodyChildCount As Int`
- `FAB(Fab As Object) As B4XDaisyScaffold`
- `FABView(Fab As B4XView, Fab As Object) As B4XDaisyScaffold`
- `FabSize(SizeDip As Int) As B4XDaisyScaffold`
- `FabMargin(MarginDip As Int) As B4XDaisyScaffold`
- `HasFab(Show As Boolean) As B4XDaisyScaffold`
- `Build As B4XView`
- `Resize(Width As Int, Height As Int)`
- `IME_HeightChanged(NewHeight As Int, OldHeight As Int)`
- `getRoot As B4XView`
- `getView As B4XView`
- `getTag As Object`
- `setTag(Tag As Object)`

## 7. Public Fields
- `mBase As B4XView`


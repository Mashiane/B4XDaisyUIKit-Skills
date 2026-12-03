# Chapter 10: Declarative Auto-Layout & Screen Scaffolding

This cookbook covers building native Android user interfaces using the **DeclarativeUI auto-layout system** (`B4XDaisyScaffold`, `B4XDaisyColumn`, `B4XDaisyRow`), verified in `B4A/B4XPageDeclarativeDemo.bas`.

---

## 1. The Declarative Paradigm

DeclarativeUI complements `B4XDaisyPageScroll` for screens that benefit from zero-coordinate vertical stacking and weighted horizontal rows:
- **Zero Coordinate Arithmetic**: Native Android `LinearLayout` manages vertical and horizontal positioning automatically.
- **Dynamic Content Reflow**: When helper/error text or collapsibles resize, sibling views reflow automatically.
- **Proportional Flex Weights**: Distribute horizontal row widths using `B4XDaisyRow.AddWithWeight(oChild, fWeight)` and `FlexFill = True`.
- **Unified Screen Slots**: `B4XDaisyScaffold` coordinates TopBar (`B4XDaisyNavbar`), scrollable `B4XDaisyColumn` body, optional `B4XDaisyDock`, and optional `B4XDaisyFab`.

---

## 2. Verified End-to-End Screen Recipe (`B4XPageDeclarativeDemo.bas`)

```b4x
Sub Class_Globals
    Private xui As XUI
    Private Root As B4XView
    Private scaffold As B4XDaisyScaffold
    Private dock As B4XDaisyDock
    Private fab As B4XDaisyFab
    Private inpName As B4XDaisyInput
    Private inpEmail As B4XDaisyInput
    Private inpCity As B4XDaisyInput
    Private inpZip As B4XDaisyInput
    Private btnSave As B4XDaisyButton
    Private btnCancel As B4XDaisyButton
End Sub

Private Sub B4XPage_Created(vRoot As B4XView)
    Root = vRoot

    ' 1. Scaffold setup
    scaffold.Initialize(Me, "scaffold")
    scaffold.Create(Root)
    scaffold.Title("Declarative Form")
    scaffold.Variant("primary")
    scaffold.WithBackNavigation(True)
    scaffold.PagePadding(16dip, 16dip, 16dip, 96dip)
    scaffold.Spacing(14dip)

    ' 2. Bottom Dock
    dock.Initialize(Me, "dock")
    dock.Size = "md"
    dock.ActiveIndex = 0
    dock.AddItem("home", "Home", "dock-home.svg")
    dock.AddItem("orders", "Orders", "dock-inbox.svg")
    dock.AddItem("settings", "Settings", "dock-settings.svg")
    scaffold.BottomDock(dock)

    ' 3. Floating Action Button
    fab.Initialize(Me, "fab")
    fab.TriggerText = ""
    fab.TriggerIconName = "plus-solid.svg"
    fab.TriggerVariant = "secondary"
    fab.TriggerCircle = True
    scaffold.FAB(fab)

    ' 4. Auto-layout Body Column
    Dim col As B4XDaisyColumn = scaffold.BodyColumn

    inpName.Initialize(Me, "inpName")
    inpName.LabelAbove = "Customer Name"
    inpName.Placeholder = "Enter customer name..."
    col.Add(inpName)

    inpEmail.Initialize(Me, "inpEmail")
    inpEmail.LabelAbove = "Email Address"
    inpEmail.InputType = "email"
    col.Add(inpEmail)

    ' Two-column row: City and Postal Code
    Dim rowLocation As B4XDaisyRow
    rowLocation.Initialize(Me, "rowLocation")
    rowLocation.Spacing = 12dip

    inpCity.Initialize(Me, "inpCity")
    inpCity.LabelAbove = "City"
    rowLocation.AddWithWeight(inpCity, 1.0)

    inpZip.Initialize(Me, "inpZip")
    inpZip.LabelAbove = "Zip Code"
    rowLocation.AddWithWeight(inpZip, 1.0)

    col.Add(rowLocation)

    ' Action Buttons (50/50 flex)
    Dim rowActions As B4XDaisyRow
    rowActions.Initialize(Me, "rowActions")
    rowActions.Spacing = 12dip

    btnSave.Initialize(Me, "btnSave")
    btnSave.Text = "Submit"
    btnSave.Variant = "primary"
    btnSave.FlexFill = True
    rowActions.AddWithWeight(btnSave, 1.0)

    btnCancel.Initialize(Me, "btnCancel")
    btnCancel.Text = "Cancel"
    btnCancel.Variant = "secondary"
    btnCancel.FlexFill = True
    rowActions.AddWithWeight(btnCancel, 1.0)

    col.Add(rowActions)

    ' 5. Build and render
    scaffold.Build
End Sub

Private Sub B4XPage_Resize(iWidth As Int, iHeight As Int)
    If scaffold.IsInitialized Then scaffold.Resize(iWidth, iHeight)
End Sub

#If B4A
Public Sub IME_HeightChanged(iNewHeight As Int, iOldHeight As Int)
    If scaffold.IsInitialized Then scaffold.IME_HeightChanged(iNewHeight, iOldHeight)
End Sub
#End If

Private Sub scaffold_Back(oTag As Object)
    B4XPages.ClosePage(Me)
End Sub
```

---

## 3. Best Practices & Rules

1. **Always Call `scaffold.Build`**: Call `.Build` after populating `scaffold.BodyColumn`.
2. **Delegate Lifecycle to Scaffold**: Forward `B4XPage_Resize` and `IME_HeightChanged` to `scaffold.Resize` and `scaffold.IME_HeightChanged`.
3. **Never Use Deprecated Flex Containers**: Never use `B4XDaisyGrid`, `B4XDaisyFlexLayout`, or `B4XDaisyFlexPanel`. Use `B4XDaisyRow` inside `B4XDaisyColumn` / `B4XDaisyScaffold` (or `B4XDaisyPageScroll` for manual layout).

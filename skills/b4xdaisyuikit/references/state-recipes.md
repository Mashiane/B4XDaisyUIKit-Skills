---
name: state-recipes
description: Native B4A 4-state UI recipes (Loading, Populated, Empty, Error) using verified B4XDaisyUIKit components.
---

# 4-State UI Recipes (Native Android / B4X)

Every data-driven screen must handle **Loading**, **Populated**, **Empty**, and **Error** states explicitly (`ux-master-doctrine.md`, `DI-11`). Never leave the user on a blank `B4XDaisyPageScroll` during network/database work or empty results.

## 1. Loading State (Skeleton / Spinner)

Use `B4XDaisyDivision` with `IsSkeleton = True` (preferred for card/list placeholders) or `B4XDaisyLoading` for inline activity indicators:

```b4x
Private Sub RenderLoadingState(pnlHost As B4XView, iPad As Int, iY As Int, iMaxW As Int) As Int
    Dim skCard As B4XDaisyDivision
    skCard.Initialize(Me, "skCard")
    skCard.AddToParent(pnlHost, iPad, iY, iMaxW, 88dip)
    skCard.Rounded = "lg"
    skCard.IsSkeleton = True
    Return iY + 88dip + 12dip
End Sub
```

## 2. Populated State

Render domain rows with `B4XDaisyCard` or `B4XDaisyList`, re-measuring height via `GetComputedHeight` and finishing with `pageScroll.AutoFit` (`RULE-LAYOUT-003`).

## 3. Empty State

Compose an explicit empty-state surface using `B4XDaisyCard` (or `B4XDaisyDivision`) + `B4XDaisyText` + an optional recovery `B4XDaisyButton`:

```b4x
Private Sub RenderEmptyState(pnlHost As B4XView, iPad As Int, iY As Int, iMaxW As Int) As Int
    Dim txtEmpty As B4XDaisyText
    txtEmpty.Initialize(Me, "txtEmpty")
    txtEmpty.AddToParent(pnlHost, iPad, iY, iMaxW, 48dip)
    txtEmpty.Text = "No records found yet."
    txtEmpty.Heading = "h3"
    iY = iY + txtEmpty.GetComputedHeight + 12dip

    Dim btnAdd As B4XDaisyButton
    btnAdd.Initialize(Me, "btnEmptyAdd")
    btnAdd.AddToParent(pnlHost, iPad, iY, iMaxW, 48dip)
    btnAdd.Text = "Create First Item"
    btnAdd.Variant = "primary"
    Return iY + btnAdd.GetComputedHeight + 12dip
End Sub
```

## 4. Error & Recovery State

Surface recoverable errors using `B4XDaisyAlert` (`Variant = "error"`) paired with a retry `B4XDaisyButton` (minimum `48dip` height) and log caught exceptions via `If B4XDaisyApp.DebugLogs Then Log(...)` (`RULE-CODE-002`):

```b4x
Private Sub RenderErrorState(pnlHost As B4XView, iPad As Int, iY As Int, iMaxW As Int, sMessage As String) As Int
    Dim alError As B4XDaisyAlert
    alError.Initialize(Me, "alError")
    alError.AddToParent(pnlHost, iPad, iY, iMaxW, 64dip)
    alError.Variant = "error"
    alError.Text = sMessage
    iY = iY + alError.GetComputedHeight + 12dip

    Dim btnRetry As B4XDaisyButton
    btnRetry.Initialize(Me, "btnRetry")
    btnRetry.AddToParent(pnlHost, iPad, iY, iMaxW, 48dip)
    btnRetry.Text = "Retry"
    btnRetry.Variant = "outline"
    Return iY + btnRetry.GetComputedHeight + 12dip
End Sub
```

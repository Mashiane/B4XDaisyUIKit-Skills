---
name: b4x-code-smells
description: Detect and remediate code smells from codesmells.org catalog across B4XDaisyUIKit skills and generated B4A code
metadata:
  category: quality
  triggers: code-smell, quality, refactoring, validation, clean-code, codesmells-org
---

# B4XDaisyUIKit Code Smell Detection

> [!NOTE]
> **Prerequisite:** **[Jerryk133/b4x-skill](https://github.com/Jerryk133/b4x-skill)** (`b4x`) serves as the baseline reference for idiomatic B4X code structure and anti-patterns (such as Java/VB contamination and uninitialized collections).

This skill detects and remediates code smells from the [Code Smells Catalog](https://www.codesmells.org/) across B4XDaisyUIKit-Skills and generated B4A code, aligned with `references/b4x-code-generation-conventions.md`.

## Purpose

Map relevant peer-reviewed code smells to B4A page modules, PowerShell gate scripts, and skill markdown artifacts without contradicting B4X compiler constraints.

## Scope

| Artifact Type | Smell Categories |
|---|---|
| Skill markdown (`SKILL.md`, `references/*.md`) | Lexical, Dispensables, Fallacious Comments |
| B4A modules (`*.bas`, `*.b4a`) | Bloaters, Change Preventers, Obfuscators, B4X Hygiene |
| PowerShell scripts (`tools/*.ps1`, `b4x-verify/references/*.ps1`) | Functional Abusers, Couplers, Silent Error Swallowing |

## Detection Rules

### 1. Lexical & B4X Naming Hygiene
| Smell | Detection | Fix |
|---|---|---|
| **Fallacious Comment** | Comment or doc example contradicts library `.bas` API | Update or remove |
| **Fallacious Method Name** | Sub name does not match behavior | Rename to match |
| **Uncommunicative Name** | Single-letter or cryptic identifiers (except loop index `i` / layout cursor `y`) | Use intention-revealing Hungarian names (`sTitle`, `iWidth`) |
| **Inconsistent Names** | Mixing terms for one concept (e.g. `.Color` vs `.Variant`) | Standardize to `.Variant` / library terms |
| **Missing Hungarian Prefix** | Plain parameter/local names (`Text`, `View`, `Margin`) that shadow globals/subs (`RULE-CODE-001` / `NEG-044`) | Apply canonical prefixes (`sText`, `vView`, `mapMargin`) |
| **Redundant What-Comment** | Comments narrating trivial assignments | Remove or extract well-named sub |

### 2. Bloaters (B4A Code / PowerShell)
| Smell | Detection | Fix |
|---|---|---|
| **Long Method** | Sub/function > 40 lines or deep nesting | Extract helper sub (`BuildHeader`, `RenderFormFields`) |
| **Large Module** | > 500 lines / mixed UI + business + HTTP logic | Split domain/repository logic out of B4XPage UI |
| **Long Parameter List** | > 4 parameters | Pass a `Map` or custom `Type` (declared inside `Class_Globals`) |
| **Data Clump** | Same 3+ layout/field parameters repeated across subs | Group into helper or `Type` |

### 3. Change Preventers & Dispensables
| Smell | Detection | Fix |
|---|---|---|
| **Shotgun Surgery** | Hardcoded dimensions/tokens repeated in many pages | Use `pageScroll.PagePadding` / `YGap` / semantic tokens |
| **Duplicated Code** | Identical component-setup blocks repeated 3+ times | Extract parameterized helper sub (`AddLabeledInput`) |
| **Dead Code** | Unreachable subs or unused `Files/` declarations | Delete |
| **Speculative Generality** | Unrequested wrappers/abstractions | YAGNI: inline or delete |

### 4. Couplers & Obfuscators
| Smell | Detection | Fix |
|---|---|---|
| **Law of Demeter Violation** | Deep chaining into internal views (`comp.mBase.Parent...`) | Use public APIs (`getBodyContainer`, `GetContentPanel`) |
| **Empty Catch Block** | `Catch` with no logging (`RULE-CODE-002` / `NEG-043`) | Log with `If B4XDaisyApp.DebugLogs Then Log(...)` |
| **Raw Pixel Magic Numbers** | Bare integers for dimensions without `dip` (`RULE-ANTI-003` / `NEG-005`) | Suffix layout constants with `dip` |
| **Colon Statement Chaining** | Multiple B4X statements separated by `:` on one line | One statement per line |

### 5. PowerShell & Script Smells
| Smell | Detection | Fix |
|---|---|---|
| **Silent `$LASTEXITCODE` Drop** | Child gate fails non-zero but caller still exits `0` | Propagate non-zero exit code |
| **Hardcoded Manifest Subsets** | Duplicating `Documented-only` lists in scripts instead of parsing `component-manifest.md` | Parse the generated manifest dynamically |
| **POSIX Command Leakage** | `sed`, `grep`, `rm -rf` in Windows PowerShell workflows | Use native PowerShell cmdlets (`Get-Content`, `Select-String`, `Set-Content`) |

## Usage

Run the existing deterministic gates first:

```powershell
# Static skill + registry validation
powershell -NoProfile -ExecutionPolicy Bypass -File tools/validate-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/check-constraints.ps1 -Strict
powershell -NoProfile -ExecutionPolicy Bypass -File tools/check-recipe-drift.ps1

# Generated B4A app pre-scan & conformance gate
powershell -NoProfile -ExecutionPolicy Bypass -File skills/b4x-verify/references/pre-scan.ps1 -AppFolder C:\b4a\workspace\<AppName>
powershell -NoProfile -ExecutionPolicy Bypass -File skills/b4x-verify/references/verify-conformance.ps1 -AppFolder C:\b4a\workspace\<AppName>
```

## Reference

- [Code Smells Catalog](https://www.codesmells.org/)
- [B4X Code Generation Conventions](../b4xdaisyuikit/references/b4x-code-generation-conventions.md)
- [b4x-verify](../b4x-verify/SKILL.md)

---
name: b4x-verify
description: Use when validating a generated B4XDaisyUIKit user interface app before build (conformance / compile-readiness / static layout gate), inspecting or navigating a built app on an Android device, OR when running a post-build visual UX review of rendered screens against supplied screenshot references, approved visual direction, Nielsen heuristics, Material Design, and WCAG 2.2 AA.
metadata:
  category: technique
  triggers: verify app, conformance check, invented api, module wiring, NumberOfModules, before build, before install, gate, coverage, user interface, development, user experience, tailwindcss, native, android, ux review, ui review, screenshot review, visual review, mobile ux review, accessibility audit, post-build review, IME form handling, keyboard form navigation, hardware Tab order, ADB UI hierarchy, UI tree, find Android element, wait for element, device navigation, navigation evidence
---

See [truth-and-accuracy.md](../b4xdaisyuikit/references/truth-and-accuracy.md) — applies to every response.

# B4X Verify

The gate between composition and build. Catches invented component APIs, unwired page modules, IME form regressions, and post-build UX defects. Operates alongside prerequisite **[Jerryk133/b4x-skill](https://github.com/Jerryk133/b4x-skill)**.

## Full Pipeline (shift-left)

```text
G0 contract -> verify-contract.ps1 (build-manifest.ps1 regenerates application-manifest.json)
  -> Stage 5 generate -> pre-scan.ps1 -> verify-conformance.ps1 -> verify-ime-forms.ps1 -Phase Static
  -> ./install.ps1 (auto-runs build-watch.ps1) -> ui-inspect.ps1 / navigate.ps1 (optional)
  -> capture-screens.ps1 -> verify-ime-forms.ps1 -Phase Runtime -> ux-review.md
```

- **verify-contract.ps1**: G0 contract-schema gate (`docs/contracts/CONTRACT-SCHEMA.md` §6). Exit 1 = do not generate.
- **build-manifest.ps1**: regenerates `application-manifest.json` (+ timestamped prior) from `contract/`, modules, and `component-provenance.json`. Never hand-edit.
- **pre-scan.ps1**: fast negative-knowledge grep (web tech, WebView, Flex/Grid, `Parent.AddView`, direct sizing, broken validator, documented-only misuse). Run before `verify-conformance.ps1`.
- **verify-conformance.ps1**: authoritative pre-build gate (conformance, API members, documented-only approval, compile-readiness, static layout). Exit 1 = do not build.
- **verify-ime-forms.ps1**: blocks builds (`-Phase Static`) when `B4XDaisyInput` forms lack focus-order contracts, IME/Enter handlers, or Activity resize dispatch; blocks release (`-Phase Runtime`) without device evidence.
- **build-watch.ps1** (`b4x-project-bootstrap`, auto-run by `install.ps1`): checks crash/ANR/`ClassNotFound`/`ResourceNotFound`, touch targets < 48dp, TalkBack labels, startup time, and jank; writes `ux-review/BUILD-WATCH-<YYYYMMDD>.md`.
- **capture-screens.ps1** + **ux-review.md**: captures device PNGs and runs post-build visual review, marking `BUILD-WATCH` items **Verified at build**.
- **check-delivery.ps1** (`references/lib/Evidence.psm1`): sole machine delivery authority (`G8`). Reads `.agent/DELIVERY.json` (written by `b4x-orchestrator/references/run-pipeline.ps1`) and returns `STALE` (`exit 1`) if any `.b4a`, `.bas`, `Files/`, or `contract/` file changed after capture.

## When to Use / NOT to Use

- **Use:** after composing pages with `b4xdaisyuikit` (before `./install.ps1`), when a page is omitted from build, when inspecting/navigating an Android UI tree, or for post-build UX review.
- **Do NOT use:** to compose pages (use `b4xdaisyuikit`), scaffold the shell (use `b4x-project-bootstrap`), or edit library source (`B4A/B4XDaisy*.bas` is immutable).

## The Quality Inspector Gate (Five Checks)

```powershell
pwsh -File <skill>/references/verify-conformance.ps1 -AppFolder C:\b4a\workspace\<AppName>
```

Exit 0 = pass, 1 = fail.

1. **Component conformance:** Every `B4XDaisy*` type referenced in `.bas` files must exist in `component-manifest.md`.
2. **API-member conformance:** Every member/event on a `Private`, `Public`, or `Dim` `B4XDaisy*` variable must exist in the extracted API corpus, with method and event argument counts matching the recorded signatures.
3. **Documented-only:** Fails on `Documented-only` components unless listed in `<AppFolder>\approved-components.json`.
4. **Compile-readiness:** Verifies `ModuleN=` / `NumberOfModules`, `B4XMainPage` presence, `FileN=` / `FileGroupN=Default Group` / `Files\`, `#AdditionalRes` targets, `Build1=` on line 1 of `.b4a`, and `B4A=true` on line 1 of every `.bas`.
5. **Static Layout & UX Gate:** Verifies `pageScroll.AutoFit` (`RULE-LAYOUT-003`), direct `navbar.BringToFront` (`RULE-INTERACT-001`), non-empty `Catch` logging (`RULE-CODE-002`), `DisallowParentIntercept` for nested gesture views (`RULE-INTERACT-002`), Hungarian prefixes (`RULE-CODE-001`), `pageScroll.Clear` (`RULE-LAYOUT-001`), and `dip` units (`RULE-ANTI-003`).

## B4XDaisyInput Form Navigation Gate

For apps with app-authored `B4XDaisyInput` fields (apps without forms pass as not applicable):

1. Copy `references/IME-VERIFICATION.template.json` to `<AppFolder>/ux-review/IME-VERIFICATION.json` and map each form module, screen contract, `Initialize` eventName, `ImeOptions` action, and Enter target (`NEWLINE` for multiline).
2. Run static gate before build (`Exit 1` blocks `./install.ps1`):
   ```powershell
   pwsh -File <skill>/references/verify-ime-forms.ps1 -AppFolder C:\b4a\workspace\<AppName> -Phase Static
   ```
3. After build, test on device and record model, Android version, keyboard, evidence file, and results (`PASS`, or `NOT_IN_SCOPE` with reason; `NOT_RUN`/`FAIL` block completion).
4. Run runtime gate before marking forms or UX review complete:
   ```powershell
   pwsh -File <skill>/references/verify-ime-forms.ps1 -AppFolder C:\b4a\workspace\<AppName> -Phase Runtime
   ```

## Automated Inspection & Repair Loop

```text
Run verify script -> PASS -> ./install.ps1
        ^              |
        |            FAIL -> Targeted fix -> Re-run (cap 3 per (gate, scope))
```

1. **Conformance / API-member fails:** Replace flagged token/member with a verified one from `component-manifest.md` and `components/<name>.md`.
2. **Compile-readiness fails:** Fix `ModuleN=` / `NumberOfModules`, `FileN=` / `FileGroupN=`, or file headers.
3. **Static layout fails:** Add `pageScroll.AutoFit` at end of render or fix `navbar.BringToFront`.
4. **Cap 3 per `(gate, scope)`:** Track in `.agent/STATE.md` as `remediation-loop-count: {<gate>: {<scope-id>: <n>}}`, appending a new `GATE-INSTANCE` node on each evaluation and resetting on pass. On a 4th failure of the same `(gate, scope)`, halt and escalate to the human (`DECISIONS.md`) per Constitution Art X and `GATE-STATE-MACHINE.md` §3.

## Testing Pyramid (70 / 20 / 10, B4X-adapted)

1. **Unit (70%):** Pure validation subs, formatters, state mappers, coordinate math (no views/HttpJob).
2. **Integration (20%):** SQLite round-trips and `HttpJob` calls against staging/recorded fixtures including retry/backoff paths.
3. **E2E (10%):** Critical journeys via `build-watch.ps1` + `capture-screens.ps1` + `ux-review.md` on a real device.

## Phase 1 Procedure (Pre-Build)

1. Run `pwsh -File <skill>/references/pre-scan.ps1 -AppFolder C:\b4a\workspace\<AppName>`. Fix FAILs and review WARNs.
2. Run `verify-conformance.ps1`; fix invented APIs, unapproved `Documented-only` components, or `.b4a` wiring defects without editing `B4A/B4XDaisy*.bas`.
3. If `B4XDaisyInput` forms exist, complete `IME-VERIFICATION.json` and pass `verify-ime-forms.ps1 -Phase Static`.
4. Loop failed static gates (max 3 per `(gate, scope)`).
5. Run `./install.ps1` ONLY on PASS (or recorded human override in `DECISIONS.md`), then read `ux-review/BUILD-WATCH-*.md`.
6. Complete device results in `IME-VERIFICATION.json` and pass `verify-ime-forms.ps1 -Phase Runtime`.

## Red flags (STOP)

| Thought | Reality |
|---|---|
| "The checker is wrong, this method exists" | Manifest is extracted from packaged library. Do not override. |
| "I'll add the method to the library .bas" | `B4A/*.bas` are immutable. Compose differently. |
| "ModuleN wiring / NumberOfModules is cosmetic" | Unwired pages are omitted from the build. Fix it. |

## Phase 2 — Visual UX Review (Post-Build)

Run **after** `./install.ps1` builds, installs, and launches on a device/emulator. Do not review from source alone.

1. **Build + install:** `./install.ps1` (preserves local data; add `-CleanInstall` only to wipe data, `-DeviceId <id>` to target one device).
2. **Inspect & navigate device:** Select device with `references/device-info.ps1` (pass `-DeviceId` consistently). Use `references/ui-inspect.ps1` for compact UI tree snapshots/waits and `references/navigate.ps1` for guarded navigation plans (see `references/device-interaction.md`).
3. **Capture screenshots:** `pwsh -File <skill>/references/capture-screens.ps1 -AppFolder C:\b4a\workspace\<AppName> -Label "LoginPage" -DeviceId "emulator-5554"`. Manual PNG drops leave G6 `OPEN` until provenance is recorded.
4. **Read build report first:** Open `<AppFolder>/ux-review/BUILD-WATCH-<YYYYMMDD>.md`, carry its warnings/errors into the Issue Register, and mark its passed checks **Verified at build**.
5. **Review:** Follow `references/ux-review.md` (`quick` 7-category or `full` 14-category audit; compare against `Design Reference` when present) together with `../b4xdaisyuikit/references/anti-slop.md` (3-finding cap, `review`/`polish`/`distill` modes) and the 6-dimension G6 quality rubric in `../b4xdaisyuikit/references/design-quality-playbook.md` (min 3 per dimension, avg >= 3.5, primary screen 4 on Distinctiveness). Emit `<AppFolder>/ux-review/UX-REVIEW-<YYYYMMDD>.md` with severity (1-5), Priority (Now/Next/Later), Confidence, `Verification Required` for runtime-only claims, screenshot path + area, drafted B4X fix tickets, summary sections, flow assessment, and Release Readiness tier.
6. **Apply fixes:** User unlocks flagged app-authored page `.bas` (pre-release per Constitution Art II.5), applies snippet, re-locks. Never edit `B4A/B4XDaisy*.bas`.
7. **Re-verify (cap 3 per `(G6, screen)`):** Re-run static gate, capture, and review until 0 `severity >= 4`, escalating on a 4th failure.

### Output Contract

- Path: `<AppFolder>/ux-review/UX-REVIEW-<YYYYMMDD>.md`; state mode (`quick` / `full`) at top.
- Separate observed vs inferred vs runtime-verification; never claim dp sizes, TalkBack, contrast ratios, or perf from screenshots alone.
- Cite existing `<AppFolder>/ux-review/screens/*.png` paths, doctrine rule IDs, and real `component-manifest.md` properties in fix tickets.

## References

- `references/verify-contract.ps1`, `references/build-contract-index.ps1`, `references/build-manifest.ps1`
- `references/pre-scan.ps1`, `references/verify-conformance.ps1`, `references/verify-ime-forms.ps1`, `references/IME-VERIFICATION.template.json`
- `references/production-hardening.md`, `references/verify-production-hardening.ps1`
- `references/capture-screens.ps1`, `references/device-info.ps1`, `references/device-interaction.md`, `references/input.ps1`, `references/adb-ui-common.ps1`, `references/ui-inspect.ps1`, `references/navigate.ps1`, `references/find-colors.py`
- `references/ux-review.md`
- `../b4x-project-bootstrap/references/build-watch.template.ps1`
- `../b4xdaisyuikit/references/component-manifest.md`, `../b4xdaisyuikit/references/ux-master-doctrine.md`, `../b4xdaisyuikit/references/design-heuristics.md`

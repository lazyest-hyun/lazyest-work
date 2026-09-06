# UI layout audit

The compile-only renderer checks the production settings pages and workspace app editor with synthetic data. It never starts `AppModel`, signs in, sends notifications or messages, changes system permissions, or opens the Teams call confirmation dialog.

Run from the repository root:

```sh
scripts/render-doc-screenshots.sh /tmp/lazyest-work-ui
```

The script restores the normal debug entry point after both successful and failed audits. The output contains PNGs and `work-ui-layout-audit.json`; a failed layout assertion returns a nonzero exit code. Build and render with the same supported macOS and Xcode installation used for the candidate release.

## Coverage

| Production surface | Variants | Renders |
| --- | --- | ---: |
| Settings: General, Calendar & Mail, Teams, Account | Signed out, connected, busy, permission pending, error; Korean/English; light/dark; 420 × 420 and 420 × 590 | 160 |
| Workspace app editor | Built-in, custom, long custom title; both languages/themes/heights | 24 |
| Optional Teams sign-in helper card | Missing, installing, setup, sign-in, sign-out; both languages/themes | 20 |
| Teams confirmation panel | Actual panel construction, both languages/themes; never shown or run modally | 4 |
| Home components | Synthetic signed-out composition, both languages/themes | 4 |
| **Total** | | **212** |

Home component screenshots document those components only. They do not exercise the live popover model, account refresh, or navigation.

## Acceptance criteria

Settings use a 52-point header and a fixed selector area. Every section starts its first card at the same position, including error, loading and permission states. Each 60-point settings row has a 22-point icon slot, a common title column, and a 128 × 28-point trailing control slot. Text and controls must remain separated.

The renderer records geometry from the actual views and checks requested versus actual window sizes. It also checks a repeated layout pass for drift, the visible pixels of the first Teams switch, editor origins across app selections, and the native confirmation panel's title, icon and button alignment rectangles. The coordinate tolerance is 0.75 points.

For the reviewed layout, the first settings card starts at `(10, 93)`, icon slots start at `x = 20`, titles at `x = 52`, and trailing control slots end at `x = 400`. Changing language or section preserves these anchors. Native confirmation content remains 420 × 196 points; its icon slot is 34 × 34 at `(24, 24)` and its title starts at `(72, 24)`.

## Review notes

The initial matrix caught a language-dependent segmented-selector width. Adding the real confirmation panel exposed an intrinsic text width that expanded the 420-point panel and an SF Symbol alignment inset that displaced its icon. Both are covered by the current assertions.

Visual review remains required. Earlier cache-only captures omitted an AppKit-backed switch despite its valid layout frame; the renderer now settles and displays native content before capturing it and checks switch visibility. The panel PNG includes the same background supplied by its native window.

Live authentication, notification delivery, calls, external URLs, downloads, drag and drop, and AppModel-driven popover resizing are outside this isolated rendering check. Release build, installed app inspection, and service behavior need their own evidence.

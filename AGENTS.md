# Notes for AI coding agents

This repository shows how to put Apple's Liquid Glass (iOS 26) into a Flutter app **by hand**: native `UIGlassEffect` and `UITabBar` platform views, plus a Dart fallback. It is a tutorial and a demo app, not a package.

## If a user asks you to add Liquid Glass to THEIR app

Follow [PROMPT.md](PROMPT.md) (Arabic: [PROMPT.ar.md](PROMPT.ar.md)). It is self-contained: the full code, the steps, the checks and the pitfalls. You only need to copy from this repo:

- `ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift`
- `lib/src/glass_support.dart`
- `lib/src/dart_glass.dart`
- `lib/src/glass_surface.dart`
- `lib/src/glass_tab_bar.dart`

## Working on this repository

- **The glass code** is `lib/src/` and `ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift`. Keep `lib/src/` free of Material and Cupertino imports (`package:flutter/...` only), so it drops into any app.
- **The package** is `lib/` (public API in `lib/uikit_liquid_glass.dart`) plus `ios/` and a no-op `android/` plugin. **The demo app** is `example/`. Its start state comes from `--dart-define`; see the README.
- **Checks:** `flutter analyze` and `flutter test`. Widget tests can't render platform views, so the native path must be checked on an iOS 26 simulator or device built with Xcode 26: `flutter test integration_test -d <iOS 26 device>`.
- **After changing the glass code**, regenerate the prompts. Never edit `PROMPT.md` or `PROMPT.ar.md` by hand; they are built from `tool/prompt/`:
  ```bash
  python tool/build_prompt.py
  python tool/build_prompt.py --check   # fails if they are stale
  ```
- **The images** (diagrams, covers) are HTML in `tool/design/`, rendered to `doc/images/` by `python tool/design/render.py`. The cover uses Apple's iPhone 17 Pro bezel PNGs from `tool/design/.apple/` when present. That folder is git-ignored: Apple's licence does not allow redistributing the bezels, so never commit them. Without them, a CSS-drawn phone is used.
- **Docs come in two languages.** Every change to `README.md` needs the same change in `README.ar.md`, and the same goes for `tool/prompt/PROMPT.en.md` and `tool/prompt/PROMPT.ar.md`. Arabic files are wrapped in `<div dir="rtl">`, with code blocks in `<div dir="ltr">`.
- **Be honest in the docs.** Don't claim to be the first or the only one: several packages exist, and the README links them. Don't claim anything was tested on a device unless it was.

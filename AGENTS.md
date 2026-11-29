# Notes for AI coding agents

This repository shows how to put Apple's Liquid Glass (iOS 26) into a Flutter app **by hand**: native `UIGlassEffect` and `UITabBar` platform views, plus a Dart fallback. It is a tutorial and a demo app, not a package.

## If a user asks you to add Liquid Glass to THEIR app

Follow [PROMPT.md](PROMPT.md) (Arabic: [PROMPT.ar.md](PROMPT.ar.md)). It is self-contained: the full code, the steps, the checks and the pitfalls. You only need to copy from this repo:

- `ios/Runner/LiquidGlass.swift`
- `lib/glass/glass_support.dart`
- `lib/glass/dart_glass.dart`
- `lib/glass/glass_surface.dart`
- `lib/glass/glass_tab_bar.dart`

## Working on this repository

- **The glass code** is `lib/glass/` and `ios/Runner/LiquidGlass.swift`. Keep `lib/glass/` free of Material and Cupertino imports (`package:flutter/...` only), so it drops into any app.
- **The demo app** is `lib/main.dart` and `lib/demo/`. Its start state comes from `--dart-define`; see the README.
- **Checks:** `flutter analyze` and `flutter test`. Widget tests can't render platform views, so the native path must be checked on an iOS 26 simulator or device built with Xcode 26: `flutter test integration_test -d <iOS 26 device>`.
- **After changing the glass code**, regenerate the prompts. Never edit `PROMPT.md` or `PROMPT.ar.md` by hand; they are built from `tool/prompt/`:
  ```bash
  python tool/build_prompt.py
  python tool/build_prompt.py --check   # fails if they are stale
  ```
- **The images** (diagrams, covers) are HTML in `tool/design/`, rendered to `docs/images/` by `python tool/design/render.py`. The cover uses Apple's iPhone 17 Pro bezel PNGs from `tool/design/.apple/` when present. That folder is git-ignored: Apple's licence does not allow redistributing the bezels, so never commit them. Without them, a CSS-drawn phone is used.
- **Docs come in two languages.** Every change to `README.md` needs the same change in `README.ar.md`, and the same goes for `tool/prompt/PROMPT.en.md` and `tool/prompt/PROMPT.ar.md`. Arabic files are wrapped in `<div dir="rtl">`, with code blocks in `<div dir="ltr">`.
- **Be honest in the docs.** Don't claim to be the first or the only one: several packages exist, and the README links them. Don't claim anything was tested on a device unless it was.

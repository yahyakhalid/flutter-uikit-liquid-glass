# Contributing

Issues and pull requests are welcome, in English or Arabic.

- **A bug on a device:** say which iPhone and iOS version, which Xcode, and what you expected. A screenshot or a screen recording helps a lot.
- **Changing the glass code** (`lib/src/`, `ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift`): run `flutter analyze` and `flutter test`, check it on an iOS 26 simulator or device, and run `python tool/build_prompt.py` so the prompts carry the new code.
- **Changing the docs:** keep `README.md` and `README.ar.md` in step, and the same for the two prompt templates in `tool/prompt/`.

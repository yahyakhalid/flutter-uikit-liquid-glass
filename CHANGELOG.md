# Changelog

## 0.1.0

- First release as a package: `flutter pub add uikit_liquid_glass`.
- `GlassTabBar`: a real `UITabBar` on iOS 26+ (Apple's floating glass bar, lens and spring), and a Dart bar elsewhere. Supports selected icons, right-to-left, and light/dark from your theme.
- `GlassSurface`: `UIVisualEffectView` + `UIGlassEffect` on iOS 26+ (regular/clear, tint, interactive, capsule or corner radius), and `DartGlass` elsewhere.
- `GlassSupport.probe()`: one check at startup for native glass.
- Native views only receive updates when something they show has changed.
- A demo app (`example/`), a guide in English and Arabic, and a ready-made prompt for AI coding agents.

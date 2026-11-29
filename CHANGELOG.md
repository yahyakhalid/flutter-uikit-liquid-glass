# Changelog

## 1.0.0

- Native glass on iOS 26 through two platform views: `UIVisualEffectView` + `UIGlassEffect` (panels and capsules) and a real `UITabBar` (the floating glass tab bar).
- A Dart fallback (`BackdropFilter`) for Android, the web and iOS before 26, behind the same two widgets: `GlassSurface` and `GlassTabBar`.
- Right-to-left support, and light/dark that follows the app's theme rather than the system.
- A demo app in English and Arabic: gallery, playground, and a native-vs-Dart comparison.
- A guide in English and Arabic, and a ready-made prompt for AI coding agents (`PROMPT.md`, `PROMPT.ar.md`).

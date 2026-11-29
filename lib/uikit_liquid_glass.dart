/// Real iOS 26 Liquid Glass for Flutter.
///
/// On iOS 26 and later, [GlassTabBar] is Apple's own `UITabBar` and [GlassSurface] is a
/// `UIVisualEffectView` with `UIGlassEffect`, hosted as platform views. Everywhere else they draw
/// [DartGlass], a `BackdropFilter` look-alike. Call [GlassSupport.probe] once before `runApp`.
library;

export 'src/dart_glass.dart' show DartGlass;
export 'src/glass_support.dart' show GlassSupport;
export 'src/glass_surface.dart' show GlassSurface, GlassStyle;
export 'src/glass_tab_bar.dart' show GlassTab, GlassTabBar;
export 'src/fallback.dart' show LiquidGlassFallback;

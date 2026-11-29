import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'demo/pages.dart';
import 'demo/palette.dart';
import 'demo/strings.dart';
import 'glass/glass_support.dart';
import 'glass/glass_surface.dart';
import 'glass/glass_tab_bar.dart';

// Optional start state, so screenshots and recordings are repeatable:
//   flutter run --dart-define=LANG=ar --dart-define=THEME=dark --dart-define=TAB=1 --dart-define=AUTOPLAY=true
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _tab = int.fromEnvironment('TAB');
const _forceDart = bool.fromEnvironment('FORCE_DART');
const _tint = int.fromEnvironment('TINT', defaultValue: -1);
const _style = String.fromEnvironment('STYLE', defaultValue: 'regular');
const _autoplay = bool.fromEnvironment('AUTOPLAY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassSupport.probe(); // once, before the first frame
  runApp(const DemoApp());
}

class DemoApp extends StatefulWidget {
  const DemoApp({super.key});

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  bool _arabic = _lang == 'ar';
  Brightness _brightness = _theme == 'dark' ? Brightness.dark : Brightness.light;
  int _tabIndex = _tab.clamp(0, 2);
  bool _dart = _forceDart;
  PlaygroundSettings _settings = PlaygroundSettings(
    tint: _tint,
    style: _style == 'clear' ? GlassStyle.clear : GlassStyle.regular,
  );

  final _scroll = [ScrollController(), ScrollController(), ScrollController()];

  @override
  void initState() {
    super.initState();
    if (_autoplay) WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void dispose() {
    for (final c in _scroll) {
      c.dispose();
    }
    super.dispose();
  }

  /// A fixed tour of the app for screen recordings (no touches needed).
  Future<void> _play() async {
    Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));
    Future<void> glide(int tab, double to, int ms) async {
      final c = _scroll[tab];
      if (!mounted || !c.hasClients) return;
      await c.animateTo(to, duration: Duration(milliseconds: ms), curve: Curves.easeInOutCubic);
    }

    while (mounted) {
      setState(() => _tabIndex = 0);
      await wait(900);
      await glide(0, 1300, 5200);
      await glide(0, 0, 3200);

      if (!mounted) return;
      setState(() => _tabIndex = 1);
      await wait(900);
      for (var i = 0; i < tints.length && mounted; i++) {
        setState(() => _settings = _settings.copyWith(tint: i));
        await wait(700);
      }
      if (!mounted) return;
      setState(() => _settings = _settings.copyWith(tint: -1, style: GlassStyle.clear));
      await glide(1, 700, 3000);
      if (!mounted) return;
      setState(() => _settings = _settings.copyWith(style: GlassStyle.regular));
      await glide(1, 0, 2400);

      if (!mounted) return;
      setState(() => _tabIndex = 2);
      await wait(900);
      await glide(2, 1100, 4800);
      await glide(2, 0, 2600);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _arabic ? S.arabic : S.en;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Liquid Glass',
      theme: ThemeData(colorSchemeSeed: accent, brightness: Brightness.light),
      darkTheme: ThemeData(colorSchemeSeed: accent, brightness: Brightness.dark),
      themeMode: _brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      // The demo flips direction itself, so it does not need flutter_localizations.
      builder: (context, child) => Directionality(
        textDirection: _arabic ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: Builder(builder: (context) {
        final media = MediaQuery.of(context);
        final chrome = Chrome(
          top: media.padding.top + 6 + 52 + 6,
          bottom: GlassTabBar.coverOf(context, forceDart: _dart),
        );

        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: IndexedStack(
                  index: _tabIndex,
                  children: [
                    GalleryPage(s: s, chrome: chrome, controller: _scroll[0]),
                    PlaygroundPage(
                      s: s,
                      chrome: chrome,
                      settings: _settings,
                      onSettings: (v) => setState(() => _settings = v),
                      forceDart: _dart,
                      onForceDart: (v) => setState(() => _dart = v),
                      brightness: _brightness,
                      controller: _scroll[1],
                    ),
                    ComparePage(s: s, chrome: chrome, brightness: _brightness, controller: _scroll[2]),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: media.padding.top + 6,
                height: 52,
                child: _Header(
                  s: s,
                  brightness: _brightness,
                  forceDart: _dart,
                  onLanguage: () => setState(() => _arabic = !_arabic),
                  onTheme: () => setState(() => _brightness =
                      _brightness == Brightness.dark ? Brightness.light : Brightness.dark),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: GlassTabBar(
                  tabs: [
                    GlassTab(label: s.tabGallery, symbol: 'square.grid.2x2', icon: Icons.grid_view_rounded),
                    GlassTab(label: s.tabPlayground, symbol: 'slider.horizontal.3', icon: Icons.tune_rounded),
                    GlassTab(label: s.tabCompare, symbol: 'rectangle.split.2x1', icon: Icons.compare_rounded),
                  ],
                  selected: _tabIndex,
                  onSelected: (i) => setState(() => _tabIndex = i),
                  tint: accent,
                  forceDart: _dart,
                  brightness: _brightness,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.s,
    required this.brightness,
    required this.forceDart,
    required this.onLanguage,
    required this.onTheme,
  });

  final S s;
  final Brightness brightness;
  final bool forceDart;
  final VoidCallback onLanguage;
  final VoidCallback onTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassSurface(
      capsule: true,
      forceDart: forceDart,
      brightness: brightness,
      padding: const EdgeInsetsDirectional.only(start: 20, end: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(s.appTitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
          TextButton(onPressed: onLanguage, child: Text(s.language)),
          IconButton(
            tooltip: brightness == Brightness.dark ? 'Light' : 'Dark',
            onPressed: onTheme,
            icon: Icon(brightness == Brightness.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
          ),
        ],
      ),
    );
  }
}

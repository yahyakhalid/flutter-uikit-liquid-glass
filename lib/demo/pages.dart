import 'package:material_ui/material_ui.dart';

import '../glass/glass_support.dart';
import '../glass/glass_surface.dart';
import 'backdrop.dart';
import 'palette.dart';
import 'strings.dart';

/// Insets the pages leave free for the floating header (top) and the glass tab bar (bottom).
class Chrome {
  const Chrome({required this.top, required this.bottom});
  final double top;
  final double bottom;
}

// ---------------------------------------------------------------------------------------------
// Gallery: a grid of colour under the glass tab bar and the glass header.

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key, required this.s, required this.chrome, this.controller});

  final S s;
  final Chrome chrome;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: controller,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, chrome.top + 8, 16, 12),
          sliver: SliverToBoxAdapter(
            child: Text(
              s.galleryHint,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, chrome.bottom + 16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemCount: 24,
            itemBuilder: (context, i) => ColourTile(index: i, s: s),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------------------------
// Playground: every knob UIGlassEffect has, on live content.

class PlaygroundSettings {
  const PlaygroundSettings({
    this.style = GlassStyle.regular,
    this.tint = -1,
    this.interactive = true,
    this.radius = 28,
  });

  final GlassStyle style;
  final int tint; // -1 = no tint, else an index into [tints]
  final bool interactive;
  final double radius;

  Color? get tintColor => tint < 0 ? null : tints[tint];

  PlaygroundSettings copyWith({GlassStyle? style, int? tint, bool? interactive, double? radius}) =>
      PlaygroundSettings(
        style: style ?? this.style,
        tint: tint ?? this.tint,
        interactive: interactive ?? this.interactive,
        radius: radius ?? this.radius,
      );
}

class PlaygroundPage extends StatelessWidget {
  const PlaygroundPage({
    super.key,
    required this.s,
    required this.chrome,
    required this.settings,
    required this.onSettings,
    required this.forceDart,
    required this.onForceDart,
    required this.brightness,
    this.controller,
  });

  final S s;
  final Chrome chrome;
  final PlaygroundSettings settings;
  final ValueChanged<PlaygroundSettings> onSettings;
  final bool forceDart;
  final ValueChanged<bool> onForceDart;
  final Brightness brightness;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: StripeBackdrop(s: s, controller: controller, padding: EdgeInsets.only(top: chrome.top)),
              ),
              Positioned.fill(
                top: chrome.top,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Bare native glass, nothing from Flutter on top: press it to see Apple's lift.
                      SizedBox(
                        width: 200,
                        height: 64,
                        child: GlassSurface(
                          capsule: true,
                          style: settings.style,
                          tint: settings.tintColor,
                          interactive: settings.interactive,
                          forceDart: forceDart,
                          brightness: brightness,
                        ),
                      ),
                      const SizedBox(height: 18),
                      // Native glass underneath, Flutter text on top.
                      SizedBox(
                        width: 300,
                        child: GlassSurface(
                          radius: settings.radius,
                          style: settings.style,
                          tint: settings.tintColor,
                          forceDart: forceDart,
                          brightness: brightness,
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(s.panelTitle(GlassSupport.native && !forceDart), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              Text(s.panelBody(GlassSupport.native && !forceDart), style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        _Controls(
          s: s,
          settings: settings,
          onSettings: onSettings,
          forceDart: forceDart,
          onForceDart: onForceDart,
          bottom: chrome.bottom,
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.s,
    required this.settings,
    required this.onSettings,
    required this.forceDart,
    required this.onForceDart,
    required this.bottom,
  });

  final S s;
  final PlaygroundSettings settings;
  final ValueChanged<PlaygroundSettings> onSettings;
  final bool forceDart;
  final ValueChanged<bool> onForceDart;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = !GlassSupport.native ? s.nativeOff : (forceDart ? s.nativeForcedOff : s.nativeOn);

    return Material(
      color: theme.colorScheme.surface,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottom + 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  GlassSupport.native && !forceDart ? Icons.check_circle : Icons.info_outline,
                  size: 18,
                  color: GlassSupport.native && !forceDart ? const Color(0xFF30D158) : theme.colorScheme.outline,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(status, style: theme.textTheme.labelLarge)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(width: 72, child: Text(s.style, style: theme.textTheme.labelLarge)),
                Expanded(
                  child: SegmentedButton<GlassStyle>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: GlassStyle.regular, label: Text(s.regular)),
                      ButtonSegment(value: GlassStyle.clear, label: Text(s.clear)),
                    ],
                    selected: {settings.style},
                    onSelectionChanged: (v) => onSettings(settings.copyWith(style: v.first)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(width: 72, child: Text(s.tint, style: theme.textTheme.labelLarge)),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(s.none),
                        selected: settings.tint < 0,
                        onSelected: (_) => onSettings(settings.copyWith(tint: -1)),
                      ),
                      for (var i = 0; i < tints.length; i++)
                        _Swatch(
                          colour: tints[i],
                          selected: settings.tint == i,
                          onTap: () => onSettings(settings.copyWith(tint: i)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                SizedBox(width: 72, child: Text(s.radius, style: theme.textTheme.labelLarge, maxLines: 2)),
                Expanded(
                  child: Slider(
                    value: settings.radius,
                    min: 0,
                    max: 48,
                    onChanged: (v) => onSettings(settings.copyWith(radius: v)),
                  ),
                ),
              ],
            ),
            SwitchListTile.adaptive(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(s.interactive),
              subtitle: Text(s.interactiveHint),
              value: settings.interactive,
              onChanged: (v) => onSettings(settings.copyWith(interactive: v)),
            ),
            SwitchListTile.adaptive(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(s.useDart),
              value: forceDart || !GlassSupport.native,
              onChanged: GlassSupport.native ? onForceDart : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.colour, required this.selected, required this.onTap});

  final Color colour;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: colour,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------
// Compare: Apple's glass and the Dart imitation over the same content.

class ComparePage extends StatelessWidget {
  const ComparePage({
    super.key,
    required this.s,
    required this.chrome,
    required this.brightness,
    this.controller,
  });

  final S s;
  final Chrome chrome;
  final Brightness brightness;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget panel({required bool dart, required String title, required String caption}) => Expanded(
          child: SizedBox(
            height: 220,
            child: GlassSurface(
              radius: 30,
              forceDart: dart,
              brightness: brightness,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(caption, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        );

    return Stack(
      children: [
        Positioned.fill(
          child: StripeBackdrop(
            s: s,
            controller: controller,
            padding: EdgeInsets.only(top: chrome.top, bottom: chrome.bottom),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: chrome.top + 8,
          bottom: chrome.bottom,
          child: Column(
            children: [
              GlassSurface(
                radius: 20,
                brightness: brightness,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(
                  GlassSupport.native ? s.compareNote : s.compareNoteNoNative,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const Spacer(),
              // Physical left/right, whatever the language: the note says "left" and "right".
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    panel(dart: false, title: s.compareNative, caption: s.compareNativeCaption),
                    const SizedBox(width: 14),
                    panel(dart: true, title: s.compareDart, caption: s.compareDartCaption),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ],
    );
  }
}

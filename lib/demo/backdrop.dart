import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'strings.dart';

/// One tile of colour with a big letter: the thing the glass bends.
class ColourTile extends StatelessWidget {
  const ColourTile({super.key, required this.index, required this.s, this.radius = 28});

  final int index;
  final S s;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colours = tileGradients[index % tileGradients.length];
    final name = s.colourNames[index % s.colourNames.length];
    final glyph = s.glyphs[index % s.glyphs.length];

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: colours,
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 16,
            top: 14,
            child: Text(
              name,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          PositionedDirectional(
            end: 12,
            bottom: -18,
            child: Text(
              glyph,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 128,
                height: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A long scrolling column of colour bands, used behind the playground and the comparison.
class StripeBackdrop extends StatelessWidget {
  const StripeBackdrop({super.key, required this.s, this.controller, this.padding = EdgeInsets.zero});

  final S s;
  final ScrollController? controller;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      padding: padding,
      itemCount: 60,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: SizedBox(height: 132, child: ColourTile(index: i, s: s, radius: 24)),
      ),
    );
  }
}

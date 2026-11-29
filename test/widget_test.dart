// Platform views cannot render in widget tests, so these cover the Dart side: the fallback glass,
// the tab bar wiring, and Arabic (RTL). The native path is checked on an iOS 26 simulator.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:liquid_glass_demo/glass/dart_glass.dart';
import 'package:liquid_glass_demo/glass/glass_support.dart';
import 'package:liquid_glass_demo/glass/glass_tab_bar.dart';
import 'package:liquid_glass_demo/demo/backdrop.dart';
import 'package:liquid_glass_demo/main.dart';

void main() {
  setUp(() => GlassSupport.debugNative = false);

  testWidgets('without native glass every surface falls back to the Dart glass', (tester) async {
    await tester.pumpWidget(const DemoApp());
    expect(find.byType(UiKitView), findsNothing);
    expect(find.byType(DartGlass), findsWidgets);
    expect(find.text('Gallery'), findsOneWidget);
  });

  testWidgets('tapping a tab switches the page', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    expect(find.text('BackdropFilter'), findsOneWidget);
  });

  testWidgets('Arabic flips the whole app to right-to-left', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.tap(find.text('عربي'));
    await tester.pumpAndSettle();
    expect(find.text('المعرض'), findsOneWidget);
    final bar = tester.element(find.byType(GlassTabBar));
    expect(Directionality.of(bar), TextDirection.rtl);
  });

  testWidgets('on iOS 26 the tab bar is a native view', (tester) async {
    GlassSupport.debugNative = true;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      GlassSupport.debugNative = false;
    });
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GlassTabBar(
          tabs: const [
            GlassTab(label: 'A', symbol: 'circle', icon: Icons.circle),
            GlassTab(label: 'B', symbol: 'square', icon: Icons.square),
          ],
          selected: 0,
          onSelected: (_) {},
        ),
      ),
    );
    expect(find.byType(UiKitView), findsOneWidget);
  });

  testWidgets('the last item of a page scrolls clear of the Dart bar', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    final list = find.byType(Scrollable).first;
    await tester.drag(list, const Offset(0, -20000));
    await tester.pumpAndSettle();
    final barTop = tester.getTopLeft(find.byType(DartGlass).last).dy;
    // The gallery's last tile is "X" (its big letter overflows the tile on purpose, so measure the tile).
    final lastTile = tester.getBottomLeft(find.ancestor(of: find.text('X'), matching: find.byType(ColourTile))).dy;
    expect(lastTile, lessThanOrEqualTo(barTop));
  });
}

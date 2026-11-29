import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uikit_liquid_glass/uikit_liquid_glass.dart';

// 0xe163 is a Material icon (Icons.circle), written raw so the test needs no Material import.
const _icon = IconData(0xe163, fontFamily: 'MaterialIcons');

Widget bar(int selected, ValueChanged<int> onSelected, {TextDirection dir = TextDirection.ltr}) => Directionality(
      textDirection: dir,
      child: GlassTabBar(
        tabs: const [
          GlassTab(label: 'A', symbol: 'circle', icon: _icon),
          GlassTab(label: 'B', symbol: 'square', icon: _icon, selectedSymbol: 'square.fill'),
        ],
        selected: selected,
        onSelected: onSelected,
      ),
    );

void main() {
  setUp(() => GlassSupport.debugNative = false);

  testWidgets('without native glass the bar is Dart and taps work', (tester) async {
    var picked = -1;
    await tester.pumpWidget(bar(0, (i) => picked = i));
    expect(find.byType(UiKitView), findsNothing);
    expect(find.byType(DartGlass), findsOneWidget);
    await tester.tap(find.text('B'));
    expect(picked, 1);
  });

  testWidgets('on iOS 26 the bar and the surface are native views', (tester) async {
    GlassSupport.debugNative = true;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      GlassSupport.debugNative = false;
    });
    await tester.pumpWidget(bar(0, (_) {}));
    expect(find.byType(UiKitView), findsOneWidget);

    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: SizedBox(width: 100, height: 40, child: GlassSurface(capsule: true))),
    ));
    expect(find.byType(UiKitView), findsOneWidget);
  });

  testWidgets('forceDart shows the fallback even where native glass exists', (tester) async {
    GlassSupport.debugNative = true;
    addTearDown(() => GlassSupport.debugNative = false);
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: GlassSurface(forceDart: true, child: SizedBox(width: 10, height: 10)),
    ));
    expect(find.byType(UiKitView), findsNothing);
    expect(find.byType(DartGlass), findsOneWidget);
  });

  test('tabs compare by value, so localized (non-const) labels do not resend the native bar', () {
    expect(const GlassTab(label: 'A', symbol: 's', icon: _icon), GlassTab(label: 'A', symbol: 's', icon: _icon));
  });
}

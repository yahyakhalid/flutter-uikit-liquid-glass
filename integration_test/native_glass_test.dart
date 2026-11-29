// Run on an iOS 26 simulator or device, built with Xcode 26:
//   flutter test integration_test -d <device id>
// On iOS 26 the demo must use the native views; anywhere else, the Dart glass. Either way it must not crash.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:liquid_glass_demo/glass/dart_glass.dart';
import 'package:liquid_glass_demo/glass/glass_support.dart';
import 'package:liquid_glass_demo/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('native glass on iOS 26, Dart glass elsewhere, and tab switching works', (tester) async {
    await GlassSupport.probe();
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();

    if (GlassSupport.native) {
      expect(Platform.isIOS, isTrue);
      expect(find.byType(UiKitView), findsWidgets);
    } else {
      expect(find.byType(UiKitView), findsNothing);
      expect(find.byType(DartGlass), findsWidgets);
      // The Dart bar is Flutter, so the test can tap it.
      await tester.tap(find.text('Compare'));
      await tester.pumpAndSettle();
      expect(find.text('BackdropFilter'), findsOneWidget);
    }
  });
}

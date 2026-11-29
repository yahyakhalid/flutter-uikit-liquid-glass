# Ready-made prompt: add Liquid Glass to your Flutter app

**How to use it:** open your own Flutter project in an AI coding agent (Claude Code, Cursor, Copilot, Codex, Gemini CLI, …) and give it everything below the line, as one message. You don't need to clone this repository: the prompt carries all the code.

It was written for Flutter 3.27 or later. Native glass needs Xcode 26 to build and iOS 26 or later to run; everywhere else your app gets a Dart look-alike.

---

## Fastest route: the package

If the user is fine with a dependency, use the package instead of copying code: run `flutter pub add uikit_liquid_glass`, import `package:uikit_liquid_glass/uikit_liquid_glass.dart`, then do Step 4 (probe), Step 5 (use it) and Step 7 (checks) below. Skip Steps 1 to 3: the package registers its native code itself. Follow the manual steps only if the user wants no dependency.

## Task

Add Apple's **Liquid Glass** (iOS 26) to this Flutter app, with no third-party package:

- On **iOS 26 and later**, use Apple's real views inside Flutter platform views:
  - a real `UITabBar` for the bottom tab bar (iOS 26 draws it as the floating glass bar, with the lens and the spring);
  - `UIVisualEffectView` + `UIGlassEffect` for glass panels.
- **Everywhere else** (Android, web, desktop, iOS before 26), use a Dart imitation built on `BackdropFilter`.
- Screens must not know which one they got: everything goes through two widgets, `GlassTabBar` and `GlassSurface`.

Work step by step, and do not skip the checks at the end.

## Step 0: look before you change anything

Find and note:

1. The Flutter version (`flutter --version`). It must be 3.27 or later, because the code uses `Color.toARGB32()` and `Color.withValues()`.
2. The package name in `pubspec.yaml` (the tests import it), and how the app imports Material: newer Flutter versions move it from `package:flutter/material.dart` to `package:material_ui/material_ui.dart`. Use whatever the app already uses.
3. `ios/Runner/AppDelegate.swift`. Which of the two shapes does it have?
   - **(A) implicit engine** (newer Flutter templates): `class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate`, with `didInitializeImplicitFlutterEngine`.
   - **(B) classic**: `GeneratedPluginRegistrant.register(with: self)` inside `application(_:didFinishLaunchingWithOptions:)`.
4. How the app shows its bottom navigation today: `BottomNavigationBar`, `NavigationBar`, `CupertinoTabBar`, a custom widget, or none.
5. How it decides light/dark (`ThemeMode`, `MediaQuery.platformBrightness`, …), and whether it supports right-to-left languages.
6. Whether `ios/` exists at all. If it doesn't, skip the Swift steps; the Dart fallback still works.

Do not change the app's minimum iOS version. The code below runs on any iOS version and only uses glass from 26 on.

## Step 1: the native code (iOS)

Add this Swift code to the **Runner** target. Pick one. **If you can't build the iOS app yourself to check, use the first route**: a hand-edited `project.pbxproj` that nobody builds can break the project silently.

- **Simplest, no Xcode project edit:** paste the block at the end of `ios/Runner/AppDelegate.swift`, after the `AppDelegate` class. Leave out its first two lines (`import Flutter`, `import UIKit`): `AppDelegate.swift` already has them. A duplicate would be harmless, but it's untidy.
- **Cleaner:** create `ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift` with the whole block, then add it to the Runner target. Either tell the user to drag it into Runner in Xcode, or edit `ios/Runner.xcodeproj/project.pbxproj` yourself. A file that is not in the target compiles silently into nothing, and the app crashes looking for `LiquidGlass`. The pbxproj edit is four entries, copied from the existing `AppDelegate.swift` entries, each with a new unique 24-hex-digit ID:
  - a `PBXBuildFile`;
  - a `PBXFileReference`;
  - a child in the Runner `PBXGroup`;
  - a line in the Runner `PBXSourcesBuildPhase`.

  If the project uses Xcode 16 synchronized folders (`PBXFileSystemSynchronizedRootGroup` in the pbxproj), there are no such entries: putting the file in `ios/Runner/` is enough.

{{FILE:ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift}}

**If it does not compile** with your Xcode 26 SDK:

- `cornerConfiguration = .corners(radius: .fixed(radius))` has had more than one Swift spelling. Try `.uniformCorners(radius: .fixed(radius))`.
- `.capsule()` and `UIGlassEffect(style: .regular / .clear)` are confirmed.
- Keep everything that uses an iOS 26 symbol inside `if #available(iOS 26.0, *)`.

## Step 2: register it

In `ios/Runner/AppDelegate.swift`, register it right after the generated plugins.

**Shape (A), implicit engine:**

```swift
func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
  GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  LiquidGlass.register(with: engineBridge.pluginRegistry)
}
```

**Shape (B), classic:**

```swift
override func application(
  _ application: UIApplication,
  didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
) -> Bool {
  GeneratedPluginRegistrant.register(with: self)
  LiquidGlass.register(with: self)
  return super.application(application, didFinishLaunchingWithOptions: launchOptions)
}
```

Nothing is needed in `Info.plist` or the `Podfile`, and nothing to install.

## Step 3: the Dart code

Create all four files exactly as written. They import only `package:flutter/...`, so they work with any design system (Material, Cupertino, your own). Create `glass_surface.dart` even if the app has nothing to put on glass yet: it costs nothing unused, and it's there when the design needs it.

`lib/src/glass_support.dart`:

{{FILE:lib/src/glass_support.dart}}

`lib/src/dart_glass.dart`:

{{FILE:lib/src/dart_glass.dart}}

`lib/src/glass_surface.dart`:

{{FILE:lib/src/glass_surface.dart}}

`lib/src/glass_tab_bar.dart`:

{{FILE:lib/src/glass_tab_bar.dart}}

## Step 4: ask once, before the first frame

In `lib/main.dart`:

```dart
import 'glass/glass_support.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassSupport.probe();
  runApp(const MyApp());
}
```

Keep anything the app already does in `main()`. Add only the two lines `ensureInitialized` and `probe`.

## Step 5: use it in the app

Replace the app's bottom navigation with `GlassTabBar`, **floating over the content**, so the page scrolls under the glass. That's what makes it look like glass:

```dart
Scaffold(
  // No bottomNavigationBar: the glass bar floats in the Stack instead.
  body: Stack(
    children: [
      Positioned.fill(child: pages[index]),   // each scrolling page adds GlassTabBar.coverOf(context) as bottom padding
      Positioned(
        left: 0, right: 0, bottom: 0,
        child: GlassTabBar(
          tabs: const [ // example labels: keep the app's own labels, language and order
            GlassTab(label: 'Home', symbol: 'house', icon: Icons.home_rounded),
            GlassTab(label: 'Search', symbol: 'magnifyingglass', icon: Icons.search_rounded),
            GlassTab(label: 'Profile', symbol: 'person', icon: Icons.person_rounded),
          ],
          selected: index,
          onSelected: (i) => setState(() => index = i),
          tint: Theme.of(context).colorScheme.primary,
          brightness: Theme.of(context).brightness, // the app's light/dark, not the system's
        ),
      ),
    ],
  ),
)
```

Rules for this step:

- **Keep the app's labels, order, selected state and navigation logic** exactly as they are. Only the bar changes.
- Map each existing icon to the closest **SF Symbol** name (`house`, `magnifyingglass`, `person`, `gearshape`, `bell`, `cart`, `heart`, `star`, `note.text`, `square.grid.2x2`, …). Keep the existing Material/Cupertino icon as `icon` for the Dart bar. If you can't check a name in Apple's SF Symbols app, list it in your report: an unknown name shows a plain circle.
- Only where the app has a separate selected icon (e.g. `NavigationDestination.selectedIcon`), keep it with `selectedIcon:`, and give the native bar the filled symbol with `selectedSymbol:` (e.g. `star.fill`). Don't add selected icons the app doesn't have.
- Don't use `Scaffold.bottomNavigationBar` together with `extendBody: true` for this bar: the Scaffold would add the bar's height to the body's padding, and `coverOf` would count it twice.
- Every scrolling page needs **bottom padding** of `GlassTabBar.coverOf(context)` (pass `forceDart:` too if you use it), so its last item is not hidden behind the bar. Setting a list's `padding` turns off its automatic safe-area padding, so keep the sides: `EdgeInsets.only(left: safe.left, right: safe.right, bottom: GlassTabBar.coverOf(context))`, where `safe = MediaQuery.paddingOf(context)`.
- **Always pass `brightness:`** from the app's theme. Native views otherwise follow the phone's system setting, and a light app on a dark-mode phone gets dark glass.
- Right-to-left works by itself: `GlassTabBar` reads `Directionality.of(context)` and flips the native bar.
- **Hide the bar** on routes where it should not be: splash, sign-in, full-screen media, and while the keyboard is open. Read the keyboard with `MediaQuery.viewInsetsOf(context).bottom > 0` from a `context` **above** the Scaffold. Inside the Scaffold's body the inset is already removed, so it always reads 0. Hide the bar by leaving it out of the `Stack` (`if (!keyboardOpen) Positioned(...)`). Recreating the native view is cheap, and it comes back with the right selection.
- **Use `GlassSurface`** (optional) where the design has floating panels: a header capsule, a mini player, a floating card. Put text and buttons in its `child`; they stay Flutter widgets. Set `interactive: true` only on glass that has no Flutter buttons on top, because touches then go to UIKit.
- **Don't put glass everywhere.** Apple uses it for controls that float above content, not for content itself.

## Step 6: tests

Platform views can't render in widget tests. Add `test/glass_test.dart`, adjusting the package name:

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:YOUR_PACKAGE/glass/dart_glass.dart';
import 'package:YOUR_PACKAGE/glass/glass_support.dart';
import 'package:YOUR_PACKAGE/glass/glass_tab_bar.dart';

// 0xe163 is just some Material icon (Icons.circle), written raw so the test needs no Material import.
Widget bar(int selected, ValueChanged<int> onSelected) => Directionality(
      textDirection: TextDirection.ltr,
      child: GlassTabBar(
        tabs: const [
          GlassTab(label: 'A', symbol: 'circle', icon: IconData(0xe163, fontFamily: 'MaterialIcons')),
          GlassTab(label: 'B', symbol: 'square', icon: IconData(0xe163, fontFamily: 'MaterialIcons')),
        ],
        selected: selected,
        onSelected: onSelected,
      ),
    );

void main() {
  testWidgets('without native glass the bar is Dart and taps work', (tester) async {
    GlassSupport.debugNative = false;
    var picked = -1;
    await tester.pumpWidget(bar(0, (i) => picked = i));
    expect(find.byType(UiKitView), findsNothing);
    expect(find.byType(DartGlass), findsOneWidget);
    await tester.tap(find.text('B'));
    expect(picked, 1);
  });

  testWidgets('on iOS 26 the bar is a native view', (tester) async {
    GlassSupport.debugNative = true;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      GlassSupport.debugNative = false;
    });
    await tester.pumpWidget(bar(0, (_) {}));
    expect(find.byType(UiKitView), findsOneWidget);
  });
}
```

If the app already has widget tests that pump the whole app, call `GlassSupport.debugNative = false` in their `setUp`.

Add one more test for the app's own main screen. It is what proves the bottom padding is right. Adapt the names:

```dart
testWidgets('the last item scrolls clear of the glass bar', (tester) async {
  GlassSupport.debugNative = false;
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -20000)); // to the very end
  await tester.pumpAndSettle();
  final barTop = tester.getTopLeft(find.byType(DartGlass)).dy;
  final lastItem = tester.getBottomLeft(find.text('Last item text')).dy; // the list's last row
  expect(lastItem, lessThanOrEqualTo(barTop));
});
```

## Step 7: checks before you say you are done

Run them, and report the real output:

1. `flutter analyze`: no new issues.
2. `flutter test`: all green, including the old tests.
3. `flutter build apk --debug` builds. A build alone does not prove the behaviour. That comes from the tests above (taps switch pages, the last item clears the bar), or from running on Android or the web, if you can.

Items 4 and 5 need a Mac. If you can't run them, **say so plainly** and list them for the user:

4. Build with **Xcode 26**, run on an **iOS 26 iPhone** or simulator, and check:
   - the floating glass tab bar appears, and the content scrolls under it and is visibly blurred and bent through the glass;
   - tapping a tab switches pages, and switching in code moves the native selection;
   - a press-and-drag on the bar moves Apple's lens;
   - in a right-to-left language, the tabs run right to left;
   - with the phone in Dark Mode and the app in light, the glass stays light;
   - the rim of the bar is not cut off at its top edge.
5. Run on an **iOS 18** simulator: the app launches and shows the Dart bar, with no crash.

## Pitfalls (read before you start)

- `Platform.isIOS` is not "has glass". Only `GlassSupport.native` is.
- **Give the native bar its full slot** (`GlassTabBar.slotHeight`, 96). UIKit draws the rim and the lifted lens outside the bar, and a tighter slot cuts them off.
- **Don't stretch the `UITabBar`** to the slot. It keeps its natural height, or a gap opens between icon and label.
- **Re-tapping the selected tab** is not reported by `UITabBar`. Add a non-cancelling tap recognizer if the app needs "scroll to top".
- **Minimise-on-scroll** (`tabBarMinimizeBehavior`) needs `UITabBarController` and a `UIScrollView`. It can't see Flutter scrolling, so don't promise it.
- **Clear glass** lets text behind it read through labels. Use regular glass for anything with text.
- **One `BackdropFilter` per glass surface** in the fallback, never one per item.
- **Performance:** a platform view makes Flutter compose extra layers. Measure on a real device, not the simulator.

When you finish, report:

- the files you added and changed;
- how you mapped each tab (label → SF Symbol → icon);
- the output of the checks;
- the checks that still need a Mac.

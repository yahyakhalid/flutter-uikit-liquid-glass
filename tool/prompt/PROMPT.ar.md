<div dir="rtl">

# برومبت جاهز: أضف زجاج آبل السائل إلى تطبيق Flutter الخاص بك

**طريقة الاستخدام:** افتح مشروع Flutter الخاص بك في أي وكيل برمجة بالذكاء الاصطناعي (Claude Code أو Cursor أو Copilot أو Codex أو Gemini CLI أو غيرها)، وأعطه كل ما تحت الخط في رسالة واحدة. لا تحتاج أن تنسخ هذا المستودع، فالبرومبت يحمل الكود كله.

كُتب لـ Flutter 3.27 أو أحدث. الزجاج الأصلي يحتاج Xcode 26 للبناء وiOS 26 أو أحدث للتشغيل، وفي غير ذلك يحصل تطبيقك على بديل يشبهه مكتوب بـ Dart.

---

## الطريق الأسرع: المكتبة

إذا كان المستخدم لا يمانع إضافة اعتمادية، فاستخدم المكتبة بدل نسخ الكود: شغّل `flutter pub add uikit_liquid_glass`، واستورد `package:uikit_liquid_glass/uikit_liquid_glass.dart`، ثم نفّذ الخطوة 4 (الفحص) والخطوة 5 (الاستخدام) والخطوة 7 (الفحوص) أدناه. تجاوز الخطوات 1 إلى 3، لأن المكتبة تسجّل كودها الأصلي بنفسها. ولا تتّبع الخطوات اليدوية إلا إذا أراد المستخدم تطبيقاً بلا اعتماديات.

## المهمة

أضف **زجاج آبل السائل** (Liquid Glass في iOS 26) إلى هذا التطبيق، من دون أي مكتبة خارجية:

- **على iOS 26 فما فوق**، استخدم واجهات آبل الحقيقية داخل platform views:
  - `UITabBar` حقيقي لشريط التبويب السفلي، يرسمه iOS 26 شريطاً زجاجياً عائماً بالعدسة والحركة النابضة؛
  - و`UIVisualEffectView` مع `UIGlassEffect` للّوحات الزجاجية.
- **في كل مكان آخر** (أندرويد، الويب، سطح المكتب، iOS قبل 26)، استخدم تقليداً مكتوباً بـ Dart مبنياً على `BackdropFilter`.
- لا يجوز أن تعرف الشاشات أيّهما وصلها: كل شيء يمر عبر عنصرين فقط، `GlassTabBar` و`GlassSurface`.

اشتغل خطوة خطوة، ولا تتجاوز الفحوص في النهاية.

## الخطوة 0: افحص قبل أن تغيّر أي شيء

ابحث عن هذه الأمور ودوّنها:

1. نسخة Flutter (`flutter --version`). يجب أن تكون 3.27 أو أحدث، لأن الكود يستخدم `Color.toARGB32()` و`Color.withValues()`.
2. اسم الحزمة في `pubspec.yaml` (تستوردها الاختبارات)، وكيف يستورد التطبيق Material: نسخ Flutter الأحدث تنقله من `package:flutter/material.dart` إلى `package:material_ui/material_ui.dart`، فاستخدم ما يستخدمه التطبيق أصلاً.
3. ملف `ios/Runner/AppDelegate.swift`. أيّ الشكلين هو؟
   - **(أ) محرك ضمني** (قوالب Flutter الأحدث): `class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate` وفيه `didInitializeImplicitFlutterEngine`.
   - **(ب) الشكل القديم**: `GeneratedPluginRegistrant.register(with: self)` داخل `application(_:didFinishLaunchingWithOptions:)`.
4. كيف يعرض التطبيق التنقل السفلي الآن: `BottomNavigationBar` أو `NavigationBar` أو `CupertinoTabBar` أو عنصر مخصص، أو لا شيء.
5. كيف يقرّر الوضع الفاتح والداكن (`ThemeMode` أو `MediaQuery.platformBrightness` أو غيرهما)، وهل يدعم اللغات التي تُكتب من اليمين لليسار.
6. هل مجلد `ios/` موجود أصلاً. إذا لم يكن موجوداً فتجاوز خطوات Swift، وسيبقى بديل Dart يعمل.

لا تغيّر الحد الأدنى لنسخة iOS في التطبيق. الكود أدناه يعمل على أي نسخة، ولا يستخدم الزجاج إلا من 26 فما فوق.

## الخطوة 1: الكود الأصلي (iOS)

أضف كود Swift التالي إلى هدف **Runner**، بإحدى طريقتين. **إذا كنت لا تستطيع بناء تطبيق iOS بنفسك لتتأكد، فاختر الطريقة الأولى**، لأن تعديل `project.pbxproj` يدوياً من دون بناء قد يكسر المشروع من دون أن يظهر أي خطأ.

- **الأبسط، بلا تعديل على مشروع Xcode:** الصق الكتلة في آخر `ios/Runner/AppDelegate.swift`، بعد صنف `AppDelegate`، ولا تنسخ أول سطرين منها (`import Flutter` و`import UIKit`)، لأنهما موجودان في الملف أصلاً. تكرارهما لا يضر، لكنه غير مرتّب.
- **الأرتب:** أنشئ ملف `ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift` فيه الكتلة كلها، ثم أضفه إلى هدف Runner. إما أن تطلب من المستخدم سحبه إلى Runner داخل Xcode، أو تعدّل `ios/Runner.xcodeproj/project.pbxproj` بنفسك. انتبه: الملف الذي لا يدخل الهدف لا يُبنى أصلاً، فينهار التطبيق وهو يبحث عن `LiquidGlass`. تعديل الـ pbxproj أربعة إدخالات تنسخها من إدخالات `AppDelegate.swift` الموجودة، ولكل واحد معرّف جديد فريد من 24 خانة hex:
  - `PBXBuildFile`؛
  - `PBXFileReference`؛
  - ابن في `PBXGroup` الخاص بـ Runner؛
  - سطر في `PBXSourcesBuildPhase` الخاص بـ Runner.

  وإذا كان المشروع يستخدم المجلدات المتزامنة في Xcode 16 (فيه `PBXFileSystemSynchronizedRootGroup` داخل الـ pbxproj)، فلا توجد هذه الإدخالات أصلاً، ويكفي أن تضع الملف في `ios/Runner/`.

<div dir="ltr">

{{FILE:ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift}}

</div>

**إذا لم يُبنَ الكود** مع حزمة Xcode 26 عندك:

- السطر `cornerConfiguration = .corners(radius: .fixed(radius))` تغيّرت كتابته في Swift أكثر من مرة، فجرّب `.uniformCorners(radius: .fixed(radius))`.
- `.capsule()` و`UIGlassEffect(style: .regular / .clear)` مؤكَّدان.
- أبقِ كل ما يستخدم رموز iOS 26 داخل `if #available(iOS 26.0, *)`.

## الخطوة 2: التسجيل

في `ios/Runner/AppDelegate.swift`، سجّل الكود مباشرة بعد سطر `GeneratedPluginRegistrant` الذي يسجّل الإضافات المولَّدة.

**الشكل (أ)، المحرك الضمني:**

<div dir="ltr">

```swift
func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
  GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  LiquidGlass.register(with: engineBridge.pluginRegistry)
}
```

</div>

**الشكل (ب)، القديم:**

<div dir="ltr">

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

</div>

لا يلزم أي تغيير في `Info.plist` ولا في `Podfile`، ولا شيء لتنصيبه.

## الخطوة 3: كود Dart

أنشئ الملفات الأربعة كما هي حرفياً. لا تستورد إلا `package:flutter/...`، فتعمل مع أي نظام تصميم (Material أو Cupertino أو نظامك الخاص). أنشئ `glass_surface.dart` حتى لو لم يكن في التطبيق بعدُ ما تضعه على الزجاج: وجوده بلا استخدام لا يكلّف شيئاً، ويكون جاهزاً حين يحتاجه التصميم.

<div dir="ltr">

`lib/src/glass_support.dart`:

{{FILE:lib/src/glass_support.dart}}

`lib/src/dart_glass.dart`:

{{FILE:lib/src/dart_glass.dart}}

`lib/src/glass_surface.dart`:

{{FILE:lib/src/glass_surface.dart}}

`lib/src/glass_tab_bar.dart`:

{{FILE:lib/src/glass_tab_bar.dart}}

</div>

## الخطوة 4: اسأل iOS مرة واحدة قبل أول إطار

في `lib/main.dart`:

<div dir="ltr">

```dart
import 'glass/glass_support.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassSupport.probe();
  runApp(const MyApp());
}
```

</div>

أبقِ كل ما يفعله التطبيق أصلاً داخل `main()`، وأضف السطرين فقط: `ensureInitialized` و`probe`.

## الخطوة 5: استخدمه في التطبيق

استبدل التنقل السفلي في التطبيق بـ `GlassTabBar` **عائماً فوق المحتوى**، حتى تمر الصفحة تحت الزجاج. هذا ما يجعله يبدو زجاجاً:

<div dir="ltr">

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
            GlassTab(label: 'الرئيسية', symbol: 'house', icon: Icons.home_rounded),
            GlassTab(label: 'بحث', symbol: 'magnifyingglass', icon: Icons.search_rounded),
            GlassTab(label: 'حسابي', symbol: 'person', icon: Icons.person_rounded),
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

</div>

قواعد هذه الخطوة:

- **أبقِ عناوين التطبيق وترتيبها وحالة الاختيار ومنطق التنقل** كما هي تماماً. الذي يتغيّر هو الشريط وحده.
- اربط كل أيقونة موجودة بأقرب اسم **SF Symbol** (`house`، `magnifyingglass`، `person`، `gearshape`، `bell`، `cart`، `heart`، `star`، `note.text`، `square.grid.2x2`، …)، وأبقِ أيقونة Material أو Cupertino الحالية في `icon` لشريط Dart. وإذا لم تستطع التأكد من اسم في تطبيق SF Symbols من آبل فاذكره في تقريرك، لأن الاسم غير الموجود يظهر دائرة فارغة.
- فقط حيث يكون للتطبيق أيقونة مختلفة للتبويب المختار (مثل `NavigationDestination.selectedIcon`)، أبقِها عبر `selectedIcon:`، وأعطِ الشريط الأصلي الرمز الممتلئ عبر `selectedSymbol:` (مثل `star.fill`). لا تُضِف أيقونات اختيار ليست في التطبيق.
- لا تستخدم `Scaffold.bottomNavigationBar` مع `extendBody: true` لهذا الشريط، لأن الـ Scaffold سيضيف ارتفاع الشريط إلى مسافة الصفحة، فيحسبه `coverOf` مرتين.
- كل صفحة فيها تمرير تحتاج **مسافة سفلية** قدرها `GlassTabBar.coverOf(context)` (ومرّر `forceDart:` أيضاً إن كنت تستخدمه)، حتى لا يختفي آخر عنصر فيها خلف الشريط. وانتبه: حين تضع `padding` لقائمة يتوقف حسابها التلقائي لمسافات المنطقة الآمنة، فاحتفظ بالجانبين هكذا: `EdgeInsets.only(left: safe.left, right: safe.right, bottom: GlassTabBar.coverOf(context))` حيث `safe = MediaQuery.paddingOf(context)`.
- **مرّر `brightness:` دائماً** من ثيم التطبيق. العناصر الأصلية تتبع إعداد النظام في الهاتف إن لم تفعل، فيظهر زجاج داكن لتطبيق فاتح على هاتف بالوضع الداكن.
- الكتابة من اليمين لليسار تعمل وحدها: `GlassTabBar` يقرأ `Directionality.of(context)` ويقلب الشريط الأصلي.
- **أخفِ الشريط** في المسارات التي لا مكان له فيها: شاشة البداية، وتسجيل الدخول، والوسائط التي تملأ الشاشة، وحين تكون لوحة المفاتيح مفتوحة. اقرأ لوحة المفاتيح بـ `MediaQuery.viewInsetsOf(context).bottom > 0` من `context` **فوق** الـ Scaffold، لأن الـ Scaffold يزيل هذه المسافة من داخل الصفحة فتظهر دائماً صفراً. وأخفِ الشريط بإخراجه من الـ `Stack` (`if (!keyboardOpen) Positioned(...)`)، فإعادة إنشاء العنصر الأصلي رخيصة، ويرجع بالتبويب المختار الصحيح.
- **استخدم `GlassSurface`** (اختياري) حيث في التصميم لوحات عائمة: كبسولة علوية، أو مشغّل صغير، أو بطاقة عائمة. ضع النص والأزرار في `child`، فتبقى عناصر Flutter عادية. ولا تضع `interactive: true` إلا على زجاج ليس فوقه أزرار Flutter، لأن اللمسات تذهب حينها إلى UIKit.
- **لا تضع الزجاج في كل مكان.** آبل تستخدمه للعناصر التي تطفو فوق المحتوى، لا للمحتوى نفسه.

## الخطوة 6: الاختبارات

العناصر الأصلية لا تُرسم في اختبارات الـ widgets. أضف `test/glass_test.dart`، مع تعديل اسم الحزمة:

<div dir="ltr">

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

</div>

إذا كان في التطبيق اختبارات تشغّل التطبيق كاملاً، أضف `GlassSupport.debugNative = false` في `setUp` الخاص بها.

وأضف اختباراً آخر لشاشة التطبيق الرئيسية، فهو الذي يثبت أن المسافة السفلية صحيحة. عدّل الأسماء:

<div dir="ltr">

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

</div>

## الخطوة 7: فحوص قبل أن تقول «خلصت»

شغّلها وانقل نتيجتها الحقيقية:

1. `flutter analyze`: لا مشاكل جديدة.
2. `flutter test`: كل الاختبارات تنجح، ومعها القديمة.
3. `flutter build apk --debug` يُبنى. البناء وحده لا يثبت السلوك: الذي يثبته هو الاختبارات أعلاه (الضغط يبدّل الصفحات، وآخر عنصر يخرج من تحت الشريط)، أو التشغيل على أندرويد أو الويب إن استطعت.

البندان 4 و5 يحتاجان ماك. إن لم تستطع تشغيلهما **فاذكر ذلك صراحةً** واكتبهما للمستخدم:

4. ابنِ بـ **Xcode 26** وشغّل على **آيفون أو محاكٍ عليه iOS 26**، وتأكد من هذه:
   - يظهر شريط التبويب الزجاجي العائم، والمحتوى يمر تحته ويُرى ضبابياً ومنكسراً من خلال الزجاج؛
   - الضغط على تبويب يبدّل الصفحة، والتبديل من الكود يحرّك الاختيار في الشريط الأصلي؛
   - الضغط مع السحب على الشريط يحرّك عدسة آبل؛
   - في لغة تُكتب من اليمين لليسار، تُرتَّب التبويبات من اليمين لليسار؛
   - والهاتف بالوضع الداكن والتطبيق فاتح، يبقى الزجاج فاتحاً؛
   - حافة الشريط لا تنقطع من الأعلى.
5. شغّل على **محاكي iOS 18**: يفتح التطبيق ويظهر فيه شريط Dart، بلا انهيار.

## أخطاء شائعة (اقرأها قبل أن تبدأ)

- `Platform.isIOS` لا يعني «الزجاج متاح». الذي يعني ذلك هو `GlassSupport.native` وحده.
- **أعطِ الشريط الأصلي مساحته كاملة** (`GlassTabBar.slotHeight`، أي 96). UIKit يرسم الحافة والعدسة المرتفعة خارج حدود الشريط، والمساحة الأضيق تقطعهما.
- **لا تمطّ `UITabBar`** على كامل المساحة. يبقى بارتفاعه الطبيعي، وإلا انفتحت فجوة بين الأيقونة والعنوان.
- **الضغط مرة ثانية على التبويب المختار** لا يبلّغ عنه `UITabBar`. أضف tap recognizer لا يلغي اللمسات إذا احتاج التطبيق «ارجع لأعلى الصفحة».
- **تصغير الشريط عند التمرير** (`tabBarMinimizeBehavior`) يحتاج `UITabBarController` و`UIScrollView`، ولا يرى تمرير Flutter. لا تَعِد به.
- **الزجاج الشفاف (clear)** يُظهر النص الذي خلفه من خلال العناوين. استخدم العادي (regular) لكل ما عليه نص.
- **في البديل، `BackdropFilter` واحد لكل سطح زجاجي**، لا واحد لكل عنصر.
- **الأداء:** العنصر الأصلي يجعل Flutter يركّب طبقات إضافية. قِس على جهاز حقيقي، لا على المحاكي.

حين تنتهي، اكتب تقريراً فيه:

- الملفات التي أضفتها والتي عدّلتها؛
- كيف قابلت كل تبويب (العنوان ← SF Symbol ← الأيقونة)؛
- نتيجة الفحوص؛
- الفحوص التي ما زالت تحتاج ماك.

</div>

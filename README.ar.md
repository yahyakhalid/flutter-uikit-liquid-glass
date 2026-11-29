<div dir="rtl">

<p align="center">
  <img src="doc/images/cover-ar.png" alt="تطبيق Flutter على iOS 26 فيه شريط تبويب ولوحات من زجاج آبل السائل الأصلي فوق مربعات ملوّنة" width="100%">
</p>

<p align="center">
  <a href="https://pub.dev/packages/uikit_liquid_glass"><img alt="pub.dev: uikit_liquid_glass" src="https://img.shields.io/pub/v/uikit_liquid_glass.svg"></a>
  <a href="LICENSE"><img alt="الرخصة: MIT" src="https://img.shields.io/badge/license-MIT-2ea44f"></a>
  <img alt="Flutter 3.50" src="https://img.shields.io/badge/Flutter-3.50-02569B">
  <img alt="iOS 26 أو أحدث، والبناء بـ Xcode 26" src="https://img.shields.io/badge/iOS-26%2B%20%C2%B7%20Xcode%2026-000000">
  <img alt="زجاج أصلي: UIGlassEffect وUITabBar على iOS 26" src="https://img.shields.io/badge/glass-native%20UIGlassEffect%20%2B%20UITabBar-0A84FF">
  <img alt="شرح بالعربية والإنكليزية، ومجرَّب من اليمين لليسار" src="https://img.shields.io/badge/guide-English%20%2B%20%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A%D8%A9%20%C2%B7%20RTL-E36209">
</p>

<p align="center"><a href="README.md">English</a> · <b>العربية</b></p>

# زجاج iOS 26 الحقيقي في Flutter، من UIKit نفسه

**ليس تقليداً مرسوماً بـ Dart: هذا `UIGlassEffect` و`UITabBar` من آبل نفسها، تستضيفهما داخل تطبيق Flutter. استخدم المكتبة الصغيرة، أو انسخ ملف Swift واحداً وامتلكه. وبديل مكتوب بـ Dart يحفظ التصميم نفسه على أندرويد والويب وأجهزة الآيفون الأقدم.**

Flutter يرسم كل بكسل بنفسه، لذلك لا يستطيع أن *يرسم* مادة آبل الجديدة. لكنه يستطيع أن **يستضيف واجهات آبل نفسها** داخل شاشة Flutter، وهذه هي الفكرة كلها: `UIVisualEffectView` مع `UIGlassEffect` للّوحات، و`UITabBar` عادي لشريط التبويب. يرسم iOS 26 هذا الشريط من تلقاء نفسه شريطاً زجاجياً عائماً، بعدسة آبل وارتفاعها عند الضغط وحركتها النابضة. هذا المستودع هو مكتبة `uikit_liquid_glass` ومعها تطبيق تجريبي كامل، وهذه الصفحة تشرح كل قطعة فيه.

<table>
  <tr>
    <td><img src="doc/images/shot-gallery-ar.png" alt="صفحة المعرض بالعربية: مربعات ملوّنة تحت شريط علوي وشريط تبويب من زجاج آبل الأصلي"></td>
    <td><img src="doc/images/shot-drag-tabbar.png" alt="إصبع يسحب على شريط التبويب الأصلي: عدسة آبل ترتفع وتكبّر التبويب الذي تحتها"></td>
    <td><img src="doc/images/shot-playground-ar-dark.png" alt="صفحة التجربة بالعربية والوضع الداكن: زجاج أصلي شفاف، والتبويبات من اليمين لليسار"></td>
  </tr>
  <tr>
    <td align="center">بالعربية، من اليمين لليسار</td>
    <td align="center">أثناء السحب: عدسة آبل نفسها</td>
    <td align="center">عربي وداكن</td>
  </tr>
</table>

<p align="center"><img src="doc/images/tour-ar.gif" alt="جولة 14 ثانية: المعرض يمر تحت الزجاج الأصلي، ثم صفحة التجربة والمقارنة" width="320"></p>

<p align="center"><sub>اللقطات والتسجيل من محاكي iPhone 17 Pro Max على iOS 26.5، والبناء بـ Xcode 26.5 وFlutter 3.50. التسجيلات الكاملة: <a href="doc/media/raw/tour-ar-dark-sim.mp4">عربي، داكن</a> · <a href="doc/media/raw/tour-en-light-sim.mp4">إنكليزي، فاتح</a>.</sub></p>

## المحتويات

- [التنصيب](#التنصيب)
- [استخدمه مع الذكاء الاصطناعي](#استخدمه-مع-الذكاء-الاصطناعي)
- [هل تستخدم مكتبة بدل هذا؟](#هل-تستخدم-مكتبة-بدل-هذا)
- [كيف يعمل](#كيف-يعمل)
- [المتطلبات](#المتطلبات)
- [خطوة بخطوة](#خطوة-بخطوة)
- [أمور انتبهنا لها](#أمور-انتبهنا-لها)
- [شغّل التطبيق](#شغّل-التطبيق)
- [الاختبارات](#الاختبارات)
- [ترتيب الملفات](#ترتيب-الملفات)

## التنصيب

<div dir="ltr">

```bash
flutter pub add uikit_liquid_glass
```

```dart
import 'package:uikit_liquid_glass/uikit_liquid_glass.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassSupport.probe(); // once: is Apple's glass available here?
  runApp(const MyApp());
}

// Anywhere in your UI:
GlassTabBar(
  tabs: const [
    GlassTab(label: 'الرئيسية', symbol: 'house', icon: Icons.home_rounded),
    GlassTab(label: 'الإعدادات', symbol: 'gearshape', icon: Icons.settings_rounded),
  ],
  selected: index,
  onSelected: (i) => setState(() => index = i),
  brightness: Theme.of(context).brightness,
)
```

</div>

على iOS 26 هذا هو `UITabBar` من آبل نفسها، وعلى أندرويد والويب والآيفونات الأقدم هو بديل Dart. وإذا تفضّل تطبيقاً بلا اعتماديات، فكل ما يلي يشرح كيف تنسخ الـ 200 سطر إلى تطبيقك بنفسك.

## استخدمه مع الذكاء الاصطناعي

[PROMPT.ar.md](PROMPT.ar.md) برومبت جاهز وكامل بذاته: فيه الكود كله والخطوات والفحوص والأخطاء الشائعة، فلا تحتاج أن تنسخ هذا المستودع. افتح مشروع Flutter **الخاص بك** في Claude Code أو Cursor أو Copilot أو Codex أو أي وكيل برمجة، والصق البرومبت. يضيف الوكيل الزجاج الأصلي على iOS 26 وبديل Dart في غيره، ويُبقي تبويباتك وعناوينك وتنقّلك كما هي.

<div dir="ltr">

```text
Follow the instructions in https://github.com/yahyakhalid/flutter-uikit-liquid-glass/blob/main/PROMPT.ar.md to add Liquid Glass to this app.
```

</div>

إذا كان وكيلك لا يفتح الروابط، الصق الملف كاملاً بدل الرابط. النسخة الإنكليزية: [PROMPT.md](PROMPT.md). والوكلاء الذين يعملون داخل هذا المستودع يقرؤون [AGENTS.md](AGENTS.md).

## هل تستخدم مكتبة بدل هذا؟

ربما. توجد مكتبات جيدة، وهذا الشرح لا يدّعي أنه الأول. اختر حسب حاجتك:

| تريد | انظر إلى |
| --- | --- |
| عناصر آبل الأصلية، ويصونها غيرك | [`cupertino_native_better`](https://pub.dev/packages/cupertino_native_better)، [`native_liquid_glass`](https://pub.dev/packages/native_liquid_glass)، [`ios_liquid_glass`](https://pub.dev/packages/ios_liquid_glass)، [`real_liquid_glass`](https://pub.dev/packages/real_liquid_glass)، [`prism_glass`](https://pub.dev/packages/prism_glass) |
| شكل زجاج واحد على كل المنصات، يرسمه shader | [`liquid_glass_widgets`](https://pub.dev/packages/liquid_glass_widgets)، [`liquid_glass_easy`](https://pub.dev/packages/liquid_glass_easy)، [`liquid_glass_renderer`](https://pub.dev/packages/liquid_glass_renderer) |
| أن تفهم الطريقة وتملك الـ 200 سطر داخل تطبيقك، أو مكتبة صغيرة تعمل هذا فقط | **هذا المستودع** (`uikit_liquid_glass`) |

امتلاك الكود يفيدك حين تحتاج شيئاً لا تعطيه المكتبة: معاملات إنشاء خاصة بك، أو دعم الكتابة من اليمين لليسار، أو وضع فاتح وداكن يتبع *ثيم تطبيقك* لا إعداد النظام. ويفيدك أيضاً حين لا تريد إضافة اعتمادية أصلية من أجل شريط تبويب واحد.

## كيف يعمل

<p align="center">
  <img src="doc/images/how-it-works-ar.png" alt="مخطط: عند التشغيل يسأل Dart الجزء الأصلي هل زجاج iOS 26 موجود. إذا نعم، يبني GlassSurface وGlassTabBar عنصر UiKitView يحمل UIVisualEffectView مع UIGlassEffect أو UITabBar. وإذا لا، يبنيان DartGlass مع BackdropFilter. ولكل عنصر أصلي قناة MethodChannel خاصة به." width="100%">
</p>

1. **فحص واحد وقرار واحد.** عند التشغيل يسأل Dart الجزء الأصلي مرة واحدة: «هل زجاج iOS 26 متاح؟». `Platform.isIOS` وحده لا يكفي، لأن `UITabBar` قبل iOS 26 يرسم الشريط القديم غير الشفاف، و`UIGlassEffect` غير موجود أصلاً.
2. **عنصران يخفيان هذا القرار.** `GlassSurface` و`GlassTabBar` يبنيان `UiKitView` إذا كان الجواب نعم، وتقليداً مكتوباً بـ Dart إذا كان لا. الشاشات لا تعرف أيّهما وصلها.
3. **لكل عنصر أصلي قناته الخاصة** باسم `liquid_glass/<kind>_<viewId>`، فيمكن أن تجتمع عدة عناصر في شاشة واحدة. يرسل Dart الأمرين `update` و`setSelected`، ويرد شريط التبويب بـ `onSelected`.

## المتطلبات

- **Xcode 26** (حزمة iOS 26 SDK). `UIGlassEffect` موجود في iOS 26 فقط، و`UITabBar` لا يظهر زجاجياً إلا إذا *بُني* التطبيق بهذه الحزمة.
- **iOS 26 أو أحدث** لترى الزجاج الأصلي. ويمكن أن يبقى الحد الأدنى لتطبيقك أقل: هذا التطبيق يدعم من iOS 15، ويرجع إلى بديل Dart تحت 26.
- **Flutter 3.50** مع Impeller (وهو الافتراضي على iOS). النسخ الأقدم من 3.x يُفترض أن تعمل، لكن هذه هي النسخة المجرَّبة هنا.

## خطوة بخطوة

### 1. اسأل مرة واحدة: هل الزجاج الأصلي موجود؟

<div dir="ltr">

```swift
// ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift
let channel = FlutterMethodChannel(name: "liquid_glass/support", binaryMessenger: messenger)
channel.setMethodCallHandler { call, result in
  guard call.method == "isSupported" else { return result(FlutterMethodNotImplemented) }
  if #available(iOS 26.0, *) { result(true) } else { result(false) }
}
```

```dart
// lib/src/glass_support.dart
static Future<void> probe() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
  try {
    _native = await _channel.invokeMethod<bool>('isSupported') ?? false;
  } on MissingPluginException {
    _native = false;
  }
}
```

</div>

استدعِ `await GlassSupport.probe()` داخل `main()` قبل `runApp`، حتى يعرف الإطار الأول الجواب.

### 2. عنصر زجاج أصلي

العنصر الأصلي (platform view) يحتاج **مصنعاً** (factory) يطلب منه Flutter العنصر، ويحتاج **العنصر** نفسه:

<div dir="ltr">

```swift
final class GlassSurfaceView: NSObject, FlutterPlatformView {
  private let container: UIView
  private let effectView = UIVisualEffectView(effect: nil)

  func view() -> UIView { container }

  private func apply(_ a: [String: Any]) {
    if #available(iOS 26.0, *) {
      let glass = UIGlassEffect(style: (a["style"] as? String) == "clear" ? .clear : .regular)
      if let tint = a["tint"] as? Int { glass.tintColor = UIColor(argb: tint) }
      glass.isInteractive = (a["interactive"] as? Bool) ?? false
      effectView.effect = glass
      // A glass view ignores layer.cornerRadius on iOS 26: its shape comes from cornerConfiguration.
      effectView.cornerConfiguration = .capsule()
    }
  }
}
```

</div>

خيارات `UIGlassEffect` قليلة: النوع (`.regular` أو `.clear`)، واللون `tintColor`، و`isInteractive` (ارتفاع الزجاج وتمدّده عند الضغط كما تفعل آبل). الملف الكامل هنا: [`ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift`](ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift).

### 3. سجّله

قالب iOS في Flutter 3.50 يستخدم محركاً ضمنياً (implicit engine)، لذلك سجّل العنصر بجانب الإضافات المولَّدة:

<div dir="ltr">

```swift
// ios/Runner/AppDelegate.swift
func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
  GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  LiquidGlass.register(with: engineBridge.pluginRegistry)
}
```

```swift
guard let registrar = registry.registrar(forPlugin: "LiquidGlass") else { return }
registrar.register(GlassSurfaceFactory(messenger: registrar.messenger()), withId: "liquid_glass/surface")
```

</div>

### 4. اعرضه من Dart

<div dir="ltr">

```dart
UiKitView(
  viewType: 'liquid_glass/surface',
  creationParams: {'style': 'regular', 'capsule': true, 'brightness': 'light'},
  creationParamsCodec: const StandardMessageCodec(),
  onPlatformViewCreated: (id) => _channel = MethodChannel('liquid_glass/surface_$id'),
)
```

</div>

يضع `GlassSurface` هذا الـ `UiKitView` في أسفل `Stack`، ويضع فوقه الـ `child` الخاص بك من Flutter. يبقى النص والأزرار عناصر Flutter عادية، والزجاج خلفها من آبل.

**نعم، الزجاج الأصلي يكسر ضوء بكسلات Flutter.** يضبّب الزجاجُ محتوى Flutter الذي تحته ويكسر انعكاسه مباشرة وأنت تمرّر الصفحة.

### 5. شريط التبويب مجرد `UITabBar`

لا يوجد في شريط التبويب أي كود خاص بالزجاج. حين يُبنى التطبيق بحزمة iOS 26، يرسم `UITabBar` المستقل الشريط الزجاجي العائم بنفسه، مع العدسة وكل شيء:

<div dir="ltr">

```swift
let items = raw.enumerated().map { index, item in
  UITabBarItem(title: item["label"] as? String,
               image: UIImage(systemName: item["symbol"] as? String ?? "circle"),
               tag: index)
}
tabBar.setItems(items, animated: false)

func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
  channel.invokeMethod("onSelected", arguments: item.tag)
}
```

</div>

حين يختار Dart تبويباً يضبط `tabBar.selectedItem`، وهذا **لا** يستدعي الـ delegate، فلا يرجع التغيير إلى Dart مرة ثانية.

ومن جهة Dart، أعطِ الشريط مساحة **أطول من الشريط نفسه**:

<div dir="ltr">

```dart
SizedBox(
  height: 96, // the bar itself is about 62
  child: UiKitView(
    viewType: 'liquid_glass/tab_bar',
    gestureRecognizers: {Factory(() => EagerGestureRecognizer())},
    // ...
  ),
)
```

</div>

يرسم UIKit حافة الزجاج والعدسة المرتفعة خارج حدود الشريط ببضع نقاط، وFlutter لا يعرض إلا ما داخل حدود العنصر الأصلي. فإذا ضيّقت المساحة انقطعت الحافة.

### 6. بديل Dart

أندرويد والويب وiOS قبل 26 يحصلون على [`DartGlass`](lib/src/dart_glass.dart). ليس زجاج آبل (لا عدسة ولا انكسار)، لكنه قريب بما يكفي لتبقى الواجهة بتصميم واحد.

- ضبابية `BackdropFilter` **واحدة** لكل سطح زجاجي، لا واحدة لكل عنصر، داخل `ClipRRect` و`RepaintBoundary`.
- تعبئة نصف شفافة بتدرّج خفيف من الأعلى للأسفل.
- حافة مرسومة: خط فاتح متدرّج، وخط رفيع داكن.
- ظل قريب بانتشار **سالب** (negative spread)، فيبقى مضبوطاً حين يصغر الشكل.

### 7. العربية واللغات التي تُكتب من اليمين لليسار

مرّر اتجاه النص من Flutter إلى الشريط الأصلي، وثبّته هناك:

<div dir="ltr">

```swift
tabBar.semanticContentAttribute = rtl ? .forceRightToLeft : .forceLeftToRight
```

</div>

عندها يتبع ترتيب التبويبات واتجاه سحب العدسة لغةَ التطبيق. تأكد أن العناوين لا تنقطع تحت العدسة، وجرّب أحجام الخط الكبيرة (Dynamic Type).

## أمور انتبهنا لها

- **الوضع الفاتح والداكن يتبع النظام لا ثيم تطبيقك.** تطبيق Flutter فاتح فقط، على هاتف بالوضع الداكن، يظهر فيه زجاج داكن دخاني بعناوين بيضاء. هذا التطبيق يرسل إضاءته لكل عنصر أصلي، فيُضبط `overrideUserInterfaceStyle`. وإذا كان تطبيقك فاتحاً فقط يمكنك أيضاً وضع `UIUserInterfaceStyle = Light` في `Info.plist`.
- **استخدم الزجاج العادي (regular) لكل ما عليه نص.** الزجاج الشفاف (clear) يُظهر نص الصفحة من خلال عناوينك.
- **الضغط مرة ثانية على التبويب المختار لا يصل.** `UITabBar` لا يبلّغ عنه، فإذا احتجت «ارجع لأعلى الصفحة» أضف tap recognizer لا يلغي اللمسات.
- **تصغير الشريط عند التمرير غير متاح** لـ `UITabBar` المستقل. هذه الميزة تخص `UITabBarController` الذي يراقب `UIScrollView`، ولا يرى تمرير Flutter. حرّك نسخة مصغّرة بنفسك، أو تجاوزها.
- **أخفِ الشريط الأصلي حين لا مكان له**: في شاشة البداية وتسجيل الدخول والصفحات التي تملأ الشاشة، وحين تظهر لوحة المفاتيح. واجعل المسافة السفلية للصفحة مساوية لارتفاع المساحة مع المنطقة الآمنة.
- **اختبارات الـ widgets لا ترسم العناصر الأصلية.** أبقِ شريط Dart في هذه الاختبارات، وافحص المسار الأصلي على المحاكي.
- **قِس الأداء على جهاز حقيقي.** العنصر الأصلي يجعل Flutter يركّب طبقات إضافية، والمحاكي لا يخبرك بالكلفة الحقيقية.
- **انتبه لمساحة القرص في الماك.** بيئات تشغيل Xcode 26 ومجلد DerivedData كبيرة.

## شغّل التطبيق

<div dir="ltr">

```bash
git clone https://github.com/yahyakhalid/flutter-uikit-liquid-glass.git
cd flutter-uikit-liquid-glass/example
flutter run    # an iOS 26 simulator shows native glass; Android shows the Dart fallback
```

</div>

يقرأ التطبيق حالته الأولى من `--dart-define`، فتكون اللقطات قابلة للتكرار:

| المتغير | القيم |
| --- | --- |
| `LANG` | `en` (الافتراضي)، `ar` |
| `THEME` | `light` (الافتراضي)، `dark` |
| `TAB` | `0` المعرض، `1` التجربة، `2` المقارنة |
| `TINT` | `-1` بلا لون، ومن `0` إلى `3` |
| `STYLE` | `regular`، `clear` |
| `FORCE_DART` | `true` يعرض بديل Dart على iOS 26 |
| `AUTOPLAY` | `true` يمرّر الصفحات ويبدّل التبويبات وحده، لتسجيل الشاشة |

## الاختبارات

<div dir="ltr">

```bash
flutter analyze
flutter test
```

</div>

اختبارات الـ widgets تغطي جهة Dart: البديل، وتبديل التبويبات، والعربية من اليمين لليسار، وخروج آخر عنصر من تحت الشريط، واختيار العنصر الأصلي على iOS 26. ملف Swift يُبنى كما هو بـ Xcode 26.5، والعناصر الأصلية فُحصت على محاكي iOS 26.5. وعلى محاكي iOS 18.6 يفتح التطبيق بشريط Dart ([لقطة](doc/images/shot-ios18-fallback.png)). أما المسار الأصلي فيغطيه اختبار تكامل (integration test) يُشغَّل على محاكٍ أو جهاز عليه iOS 26:

<div dir="ltr">

```bash
flutter test integration_test -d <device id>
```

</div>

## ترتيب الملفات

<div dir="ltr">

```text
lib/src/glass_support.dart   the one-time probe
lib/src/glass_surface.dart   GlassSurface: UIGlassEffect, or the Dart glass
lib/src/glass_tab_bar.dart   GlassTabBar: UITabBar, or a Dart bar
lib/src/dart_glass.dart      the Dart fallback
ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift   every native piece, in one file
example/                       the demo app (pages, colours, strings)
example/integration_test/      the native path, run on an iOS 26 simulator or device
PROMPT.md, PROMPT.ar.md        the ready-made prompt for AI agents (built by tool/build_prompt.py)
AGENTS.md                      notes for agents working on this repository
```

</div>

لتستخدمه بلا المكتبة: انسخ `lib/src/` و`ios/uikit_liquid_glass/Sources/uikit_liquid_glass/LiquidGlass.swift`، والصق ملف Swift في هدف Runner (أو في آخر `AppDelegate.swift`)، ثم أضف سطر `LiquidGlass.register` إلى `AppDelegate`.

## الرخصة

[MIT](LICENSE). استخدمه وعدّله وانشره.

</div>

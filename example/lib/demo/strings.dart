/// The demo's two languages. Kept as plain maps so the guide stays dependency-free.
class S {
  const S._(this.ar);

  final bool ar;

  static const en = S._(false);
  static const arabic = S._(true);

  String get appTitle => ar ? 'زجاج سائل' : 'Liquid Glass';
  String get tabGallery => ar ? 'المعرض' : 'Gallery';
  String get tabPlayground => ar ? 'التجربة' : 'Playground';
  String get tabCompare => ar ? 'المقارنة' : 'Compare';

  String get galleryHint =>
      ar ? 'مرّر الصفحة وشوف الزجاج فوق الألوان' : 'Scroll and watch the glass bend the colours';

  String get nativeOn => ar ? 'زجاج آبل الأصلي: يعمل (iOS 26)' : 'Native glass: on (iOS 26)';
  String get nativeOff =>
      ar ? 'زجاج آبل غير متاح هنا: البديل المكتوب بـ Dart' : 'Native glass not available: Dart fallback';
  String get nativeForcedOff => ar ? 'تعرض الآن البديل المكتوب بـ Dart' : 'Showing the Dart fallback';

  String get style => ar ? 'النوع' : 'Style';
  String get regular => ar ? 'عادي' : 'Regular';
  String get clear => ar ? 'شفاف' : 'Clear';
  String get tint => ar ? 'اللون' : 'Tint';
  String get none => ar ? 'بلا' : 'None';
  String get interactive => ar ? 'يتفاعل مع اللمس' : 'Interactive';
  String get interactiveHint =>
      ar ? 'اضغط على الكبسولة واسحب إصبعك' : 'Press the capsule and drag your finger';
  String get radius => ar ? 'استدارة الزوايا' : 'Corner radius';
  String get useDart => ar ? 'اعرض بديل Dart' : 'Use the Dart fallback';
  String panelTitle(bool native) => native
      ? (ar ? 'نص Flutter فوق زجاج أصلي' : 'Flutter text on native glass')
      : (ar ? 'نص Flutter فوق زجاج Dart' : 'Flutter text on Dart glass');
  String panelBody(bool native) => native
      ? (ar ? 'الزجاج من UIKit، والنص والأزرار من Flutter.' : 'The glass comes from UIKit; the text and buttons are Flutter.')
      : (ar ? 'هنا الزجاج تقليد بـ BackdropFilter، لأن زجاج آبل غير متاح.' : 'Here the glass is a BackdropFilter imitation: Apple’s glass is not available.');

  String get compareNative => 'UIGlassEffect';
  String get compareDart => 'BackdropFilter';
  String get compareNativeCaption => ar ? 'آبل' : 'Apple';
  String get compareDartCaption => ar ? 'Dart' : 'Dart';
  String get compareNote => ar
      ? 'نفس المحتوى تحت اللوحتين. اليسار زجاج آبل، واليمين تقليد مكتوب بـ Dart.'
      : 'Same content under both panels. Left: Apple’s glass. Right: a Dart imitation.';
  String get compareNoteNoNative => ar
      ? 'هذا الجهاز ما يدعم زجاج آبل، فاللوحتان من Dart.'
      : 'This device has no native glass, so both panels are Dart.';

  String get language => ar ? 'English' : 'عربي';

  List<String> get colourNames => ar
      ? const ['مرجاني', 'محيطي', 'ليموني', 'عنبي', 'شمسي', 'نعناعي', 'وردي', 'سماوي', 'حبري', 'رملي', 'ورقي', 'برقوقي']
      : const ['Coral', 'Ocean', 'Lime', 'Grape', 'Sun', 'Mint', 'Rose', 'Sky', 'Ink', 'Sand', 'Leaf', 'Plum'];

  List<String> get glyphs => ar
      ? const ['أ', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ع', 'غ', 'ف', 'ق', 'ك', 'ل', 'م']
      : const ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X'];
}

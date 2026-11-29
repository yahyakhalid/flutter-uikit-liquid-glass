/// Registered on every platform except iOS. There is no native code there: the widgets draw the
/// Dart fallback, so registration has nothing to do.
class LiquidGlassFallback {
  LiquidGlassFallback._();

  /// Called by Flutter's plugin registrant.
  static void registerWith() {}
}

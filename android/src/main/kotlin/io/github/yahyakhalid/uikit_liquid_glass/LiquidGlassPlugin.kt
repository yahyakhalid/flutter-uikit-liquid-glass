package io.github.yahyakhalid.uikit_liquid_glass

import io.flutter.embedding.engine.plugins.FlutterPlugin

/**
 * Android has no Liquid Glass, so there is nothing native to register: the widgets draw the Dart fallback.
 * This class exists so the package declares Android support.
 */
class LiquidGlassPlugin : FlutterPlugin {
  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {}

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {}
}

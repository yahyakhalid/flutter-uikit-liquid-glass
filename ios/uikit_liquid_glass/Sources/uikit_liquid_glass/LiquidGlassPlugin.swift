import Flutter
import UIKit

/// The package's entry point. Flutter registers it for you; all the work is in LiquidGlass.swift.
public class LiquidGlassPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    LiquidGlass.register(registrar: registrar)
  }
}

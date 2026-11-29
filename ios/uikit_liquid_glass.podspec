#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint uikit_liquid_glass.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'uikit_liquid_glass'
  s.version          = '0.1.0'
  s.summary          = 'Native iOS 26 Liquid Glass (UIGlassEffect, UITabBar) for Flutter.'
  s.description      = <<-DESC
Hosts Apple's own UIGlassEffect and UITabBar inside Flutter as platform views on iOS 26, with a Dart fallback elsewhere.
                       DESC
  s.homepage         = 'https://github.com/yahyakhalid/flutter-uikit-liquid-glass'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'akkadX' => 'hi@akkadx.com' }
  s.source           = { :path => '.' }
  s.source_files = 'uikit_liquid_glass/Sources/uikit_liquid_glass/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  s.resource_bundles = {'uikit_liquid_glass_privacy' => ['uikit_liquid_glass/Sources/uikit_liquid_glass/PrivacyInfo.xcprivacy']}
end

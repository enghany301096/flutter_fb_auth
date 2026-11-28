#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint flutter_fb_auth.podspec' to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'flutter_fb_auth'
  s.version          = '1.0.0'
  s.summary          = 'Facebook Login for Flutter on iOS, built on Facebook SDK 19.'
  s.description      = <<-DESC
  Facebook Login for Flutter on iOS, built on Facebook SDK 19.
  Fork of flutter_facebook_auth by Darwin Morocho (MIT).
                       DESC
  s.homepage         = 'https://github.com/enghany301096/flutter_fb_auth'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'enghany301096' => 'https://github.com/enghany301096' }
  s.source           = { :path => '.' }
  # Sources live under the Swift Package layout (ios/flutter_fb_auth/Sources/...).
  # CocoaPods consumers read the same files from this relative path.
  s.source_files = 'flutter_fb_auth/Sources/flutter_fb_auth/**/*.{h,m,swift}'
  s.dependency 'Flutter'

  s.dependency 'FBSDKLoginKit', '~> 19.0'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end

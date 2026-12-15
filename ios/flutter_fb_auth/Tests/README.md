# iOS native regression test

Use Flutter, Xcode 26.4 or newer, and an installed iOS simulator. Swift Package Manager downloads the Facebook SDK on the first run. The test supplies a stand-in for `LoginManager.logIn` that captures the completion, so it can cancel the login without presenting UI or using Facebook credentials.

From the repository root, set `FLUTTER_ROOT` to the Flutter SDK directory and run the following in a shell. The commands prepare a copy of the package and wrap Flutter’s cached iOS engine in the sibling `FlutterFramework` package it expects.

```sh
"$FLUTTER_ROOT/bin/flutter" precache --ios
native_test_dir="$(mktemp -d)"
ditto ios/flutter_fb_auth "$native_test_dir/flutter_fb_auth"
mkdir -p "$native_test_dir/FlutterFramework"
ditto "$FLUTTER_ROOT/bin/cache/artifacts/engine/ios/Flutter.xcframework" \
  "$native_test_dir/FlutterFramework/Flutter.xcframework"

cat > "$native_test_dir/FlutterFramework/Package.swift" <<'SWIFT'
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FlutterFramework",
    products: [.library(name: "FlutterFramework", targets: ["Flutter"])],
    targets: [.binaryTarget(name: "Flutter", path: "Flutter.xcframework")]
)
SWIFT

cd "$native_test_dir/flutter_fb_auth"
xcodebuild -list
xcrun simctl list devices available
```

Set `SIMULATOR_UDID` to an available simulator’s UDID, then run the test from the copied package directory.

```sh
xcodebuild test \
  -scheme flutter-fb-auth \
  -destination "platform=iOS Simulator,id=$SIMULATOR_UDID" \
  -only-testing:flutter_fb_authTests/FacebookAuthTests/testOverlappingLoginRepliesToEachCallerOnce
```

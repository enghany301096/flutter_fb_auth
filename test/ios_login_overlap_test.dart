import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'second iOS login receives OPERATION_IN_PROGRESS while the first stays pending',
    () async {
      final root = Directory.current.path;
      final workDir = Directory('$root/build/ios_overlap_test')
        ..createSync(recursive: true);
      final moduleCache = Directory('${workDir.path}/module-cache')
        ..createSync(recursive: true);
      final binary = '${workDir.path}/facebook_auth_overlap_test';

      Future<void> compileModule(
        String name,
        String source, {
        List<String> extraArgs = const [],
      }) async {
        final result = await Process.run('swiftc', [
          '-emit-module',
          '-emit-library',
          '-module-name',
          name,
          '-module-cache-path',
          moduleCache.path,
          '-I',
          workDir.path,
          '-L',
          workDir.path,
          '-Xlinker',
          '-rpath',
          '-Xlinker',
          workDir.path,
          ...extraArgs,
          '-o',
          '${workDir.path}/lib$name.dylib',
          source,
        ]);
        expect(
          result.exitCode,
          0,
          reason:
              'Failed to compile $name stub:\n${result.stdout}\n${result.stderr}',
        );
      }

      await compileModule('UIKit', '$root/test/ios/stubs/UIKit.swift');
      await compileModule(
        'Flutter',
        '$root/test/ios/stubs/Flutter.swift',
        extraArgs: const ['-lUIKit'],
      );
      await compileModule(
        'FBSDKLoginKit',
        '$root/test/ios/stubs/FBSDKLoginKit.swift',
        extraArgs: const ['-lUIKit'],
      );

      final compile = await Process.run('swiftc', [
        '-module-cache-path',
        moduleCache.path,
        '-I',
        workDir.path,
        '-L',
        workDir.path,
        '-lUIKit',
        '-lFlutter',
        '-lFBSDKLoginKit',
        '-Xlinker',
        '-rpath',
        '-Xlinker',
        workDir.path,
        '-o',
        binary,
        '$root/ios/flutter_fb_auth/Sources/flutter_fb_auth/FacebookAuth.swift',
        '$root/test/ios/facebook_auth_overlap_test.swift',
      ]);
      expect(
        compile.exitCode,
        0,
        reason:
            'Failed to compile iOS overlap harness:\n${compile.stdout}\n${compile.stderr}',
      );

      final run = await Process.run(binary, const []);
      expect(
        run.exitCode,
        0,
        reason: 'iOS overlap harness failed:\n${run.stdout}\n${run.stderr}',
      );
      expect(run.stdout.toString(), contains('PASS'));
    },
    skip: Platform.isMacOS ? false : 'iOS plugin Swift harness requires macOS',
  );
}

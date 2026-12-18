import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('iOS mapper reconstructs the capability mask for Cast SDK 4.8.4', () {
    final source = File(
      'ios/flutter_chrome_cast/Sources/flutter_chrome_cast/Extensions/'
      'MediaStatusExtensions.swift',
    ).readAsStringSync();

    expect(
      source,
      isNot(
        contains(
          'dict["supportedMediaCommands"] = self.supportedMediaCommands\n',
        ),
      ),
    );
    expect(source, contains('supportedMediaCommandsMask'));
    expect(source, contains('isMediaCommandSupported(command)'));
  });
}

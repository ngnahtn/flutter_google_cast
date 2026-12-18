import 'package:flutter_chrome_cast/entities/cast_options.dart';
import 'package:flutter_chrome_cast/entities/discovery_criteria.dart';
import 'package:flutter_chrome_cast/models/android/android_cast_options.dart';
import 'package:flutter_chrome_cast/models/ios/ios_cast_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GoogleCastOptions.androidReceiverCompatible', () {
    test('defaults to true for Cast Connect receivers', () {
      final options = GoogleCastOptions();

      expect(options.toMap()['androidReceiverCompatible'], isTrue);
    });

    test('serializes an explicit false value', () {
      final options = GoogleCastOptions(androidReceiverCompatible: false);

      expect(options.toMap()['androidReceiverCompatible'], isFalse);
    });

    test('is configurable through Android and iOS platform options', () {
      final androidOptions = GoogleCastOptionsAndroid(
        appId: 'CC1AD845',
        androidReceiverCompatible: false,
      );
      final iosOptions = IOSGoogleCastOptions(
        GoogleCastDiscoveryCriteriaInitialize.initWithApplicationID(
          'CC1AD845',
        ),
        androidReceiverCompatible: false,
      );

      expect(androidOptions.toMap()['androidReceiverCompatible'], isFalse);
      expect(iosOptions.toMap()['androidReceiverCompatible'], isFalse);
    });
  });
}

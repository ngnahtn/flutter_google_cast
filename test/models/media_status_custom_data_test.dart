import 'package:flutter_chrome_cast/lib.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const customData = <String, dynamic>{
    'appStatus': <String, dynamic>{'schemaVersion': 1},
  };

  test('Android media status maps top-level customData', () {
    final status = GoogleCastAndroidMediaStatus.fromMap({
      'mediaSessionId': 1,
      'playerState': 'PLAYING',
      'playbackRate': 1,
      'volume': {'level': 0.5, 'muted': false},
      'repeatMode': 'OFF',
      'activeTrackIds': '[]',
      'customData': customData,
    });

    expect(status.customData, customData);
  });

  test('iOS media status maps top-level customData', () {
    final status = GoogleCastIOSMediaStatus.fromMap({
      'mediaSessionID': 1,
      'playerState': CastMediaPlayerState.playing.index,
      'playbackRate': 1,
      'volume': 0.5,
      'isMuted': false,
      'repeatMode': GoogleCastMediaRepeatMode.off.index,
      'customData': customData,
    });

    expect(status.customData, customData);
  });
}

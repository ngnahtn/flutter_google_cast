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

  test('iOS reports connected only after binding the media client', () {
    final sessionManager = File(
      'ios/flutter_chrome_cast/Sources/flutter_chrome_cast/'
      'SessionManagerMethodChannel.swift',
    ).readAsStringSync();
    final remoteMediaClient = File(
      'ios/flutter_chrome_cast/Sources/flutter_chrome_cast/'
      'RemoteMediaClienteMethodChannel.swift',
    ).readAsStringSync();

    expect(
      sessionManager,
      contains(
        'if RemoteMediaClienteMethodChannel.instance.startListen(',
      ),
    );
    expect(sessionManager, contains('session.remoteMediaClient'));
    expect(sessionManager, isNot(contains('DispatchQueue.main.async {')));
    expect(remoteMediaClient, contains('activeRemoteMediaClient'));
    expect(
      remoteMediaClient,
      contains(
        'public func startListen(_ remoteMediaClient: '
        'GCKRemoteMediaClient? = nil) -> Bool',
      ),
    );
    expect(remoteMediaClient, contains('guard let remoteMediaClient else'));
  });

  test('iOS retries a delayed media client and cannot stay connecting', () {
    final source = File(
      'ios/flutter_chrome_cast/Sources/flutter_chrome_cast/'
      'SessionManagerMethodChannel.swift',
    ).readAsStringSync();

    expect(source, contains('bindMediaClientAndPublishConnected'));
    expect(source, contains('mediaClientBindRetryDelay'));
    expect(source, contains('DispatchQueue.main.asyncAfter'));
    expect(source, contains('endSessionAndStopCasting(false)'));
    expect(source, contains('emitNoSession()'));
  });

  test('iOS LOAD completes Flutter only after the Cast request settles', () {
    final source = File(
      'ios/flutter_chrome_cast/Sources/flutter_chrome_cast/'
      'RemoteMediaClienteMethodChannel.swift',
    ).readAsStringSync();

    expect(source, contains('GCKRequestDelegate'));
    expect(source, contains('request.delegate = requestDelegate'));
    expect(source, contains('requestDidComplete'));
    expect(source, contains('didFailWithError'));
    expect(source, contains('didAbortWith abortReason'));
    expect(source, isNot(contains('result(request.toMap())')));
  });

  test('iOS LOAD preserves numeric fields from StandardMessageCodec', () {
    final source = File(
      'ios/flutter_chrome_cast/Sources/flutter_chrome_cast/'
      'RemoteMediaClienteMethodChannel.swift',
    ).readAsStringSync();

    expect(
      source,
      contains('arguments["playPosition"] as? NSNumber'),
    );
    expect(source, contains('playPosition.doubleValue'));
    expect(
      source,
      contains('arguments["playbackRate"] as? NSNumber'),
    );
    expect(source, contains('playbackRate.floatValue'));
    expect(
      source,
      isNot(contains('arguments["playPosition"] as? TimeInterval')),
    );
    expect(
      source,
      isNot(contains('arguments["playbackRate"] as? Float')),
    );
  });

  test('media finished does not cancel an in-flight iOS LOAD', () {
    final source = File(
      'ios/flutter_chrome_cast/Sources/flutter_chrome_cast/'
      'RemoteMediaClienteMethodChannel.swift',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'if client.mediaStatus?.idleReason == .finished {\n'
        '            onMediaFinished()\n'
        '        }',
      ),
    );

    final mediaFinishedBody = RegExp(
      r'private func onMediaFinished\(\) \{([\s\S]*?)\n    \}',
    ).firstMatch(source)?.group(1);
    expect(mediaFinishedBody, isNotNull);
    expect(mediaFinishedBody, isNot(contains('cancelPendingLoadRequests')));
    expect(mediaFinishedBody, isNot(contains('activeRemoteMediaClient')));

    final sessionEndBody = RegExp(
      r'public func onSessionEnd\(\)\{([\s\S]*?)\n    \}',
    ).firstMatch(source)?.group(1);
    expect(sessionEndBody, isNotNull);
    expect(sessionEndBody, contains('cancelPendingLoadRequests'));
  });
}

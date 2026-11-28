import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('permessi iOS per foto del profilo, fotocamera e allegati', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, contains('<key>NSCameraUsageDescription</key>'));
    expect(plist, contains('Serve per fotografare ricevute e fatture.'));
    expect(plist, contains('<key>NSPhotoLibraryUsageDescription</key>'));
    expect(plist, contains('foto del profilo e le foto di ricevute e fatture'));
  });

  test('Android può aprire fotocamera e URL HTTPS senza permesso CAMERA', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android.media.action.IMAGE_CAPTURE'));
    expect(manifest, contains('android.intent.action.VIEW'));
    expect(manifest, contains('android:scheme="https"'));
    expect(manifest, isNot(contains('android.permission.CAMERA')));
  });
}

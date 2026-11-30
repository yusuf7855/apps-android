import 'package:mood_app/config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('config is valid', () {
    expect(appConfig.appId, 'mood');
    expect(appConfig.backupStores, isNotEmpty);
  });
}

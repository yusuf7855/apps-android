import 'package:sleep_app/config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('config is valid', () {
    expect(appConfig.appId, 'sleep');
    expect(appConfig.backupStores, isNotEmpty);
  });
}

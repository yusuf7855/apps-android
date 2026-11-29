import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

/// iOS/Android: the database lives in Application Support, which is not
/// visible in the Files app but is included in iCloud/Google device backups.
Future<Database> openPlatformDatabase(String name) async {
  final dir = await getApplicationSupportDirectory();
  await dir.create(recursive: true);
  return databaseFactoryIo.openDatabase(p.join(dir.path, name));
}

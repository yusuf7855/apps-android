import 'package:sembast_web/sembast_web.dart';

/// Web (used for quick previews/demos): IndexedDB-backed database.
Future<Database> openPlatformDatabase(String name) =>
    databaseFactoryWeb.openDatabase(name);

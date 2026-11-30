import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

const _sounds = ['chime.caf'];

Future<void> installSounds() async {
  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  try {
    final library = await getLibraryDirectory();
    final dir = Directory('${library.path}/Sounds');
    await dir.create(recursive: true);
    for (final name in _sounds) {
      final file = File('${dir.path}/$name');
      final data = await rootBundle.load('assets/sounds/$name');
      if (await file.exists() && await file.length() == data.lengthInBytes) {
        continue;
      }
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
    }
  } catch (e, st) {
    Log.e('sounds', e, st);
  }
}

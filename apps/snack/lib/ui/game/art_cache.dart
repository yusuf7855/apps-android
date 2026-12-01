import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../../game/catalog.dart';

/// Decoded 3D emoji for the game canvas (drawn with drawImageRect).
/// Loaded once per name and kept for the app's lifetime (a few hundred KB).
class ArtCache {
  ArtCache._();

  static final instance = ArtCache._();

  final _images = <String, ui.Image>{};
  final _loading = <String, Future<void>>{};

  ui.Image? operator [](String name) => _images[name];

  Future<void> load(Iterable<String> names) => Future.wait([
    for (final n in names) _loading.putIfAbsent(n, () => _load(n)),
  ]);

  Future<void> _load(String name) async {
    try {
      final data = await rootBundle.load(art(name));
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: 160,
      );
      final frame = await codec.getNextFrame();
      _images[name] = frame.image;
    } catch (_) {
      // Missing art draws a plain shape instead.
    }
  }
}

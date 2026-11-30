// Checks every apps/<app>/store/listing.md against the store limits, so
// metadata is never rejected for being too long or incomplete.
//
//   dart run tools/check_listings.dart            # all apps
//   dart run tools/check_listings.dart habit kids # some apps
//
// A listing has one `## <Language> (<locale>)` section per store language.
// In each section:
//   **<Field> (<limit>):** <value>   — value must fit the limit (characters)
//   **<Description label>:**          — followed by the full description
//                                       (Play and the App Store: ≤ 4000)
// Exits with 1 and lists every problem when something is wrong.
import 'dart:io';

/// Store languages every listing must cover, by locale prefix.
const requiredLocales = ['tr', 'en', 'de', 'es', 'fr', 'pt', 'id'];

/// Play / App Store full-description limit.
const descriptionLimit = 4000;

final _limitLine = RegExp(r'^\*\*(.+?)\((\d+)\):\*\*\s?(.*)$');
final _labelLine = RegExp(r'^\*\*([^*(]+):\*\*\s*$');
final _heading = RegExp(r'^## (.+)$');
final _locale = RegExp(r'\(([a-z]{2})(?:-[A-Z]{2})?[,)]');
final _placeholder = RegExp(r'\[(?:URL|[A-ZÇĞİÖŞÜ][A-ZÇĞİÖŞÜ _/-]{2,})\]');

void main(List<String> args) {
  final root = Directory('apps');
  final apps = args.isNotEmpty
      ? args
      : [
          for (final d in root.listSync().whereType<Directory>())
            if (File('${d.path}/store/listing.md').existsSync())
              d.uri.pathSegments.where((s) => s.isNotEmpty).last,
        ];
  apps.sort();
  final problems = <String>[];
  for (final app in apps) {
    final file = File('apps/$app/store/listing.md');
    if (!file.existsSync()) {
      problems.add('$app: no store/listing.md');
      continue;
    }
    problems.addAll(checkListing(app, file.readAsLinesSync()));
  }
  if (problems.isEmpty) {
    stdout.writeln('Store listings OK: ${apps.join(', ')}');
    return;
  }
  stderr.writeln(problems.join('\n'));
  stderr.writeln('${problems.length} problem(s).');
  exitCode = 1;
}

/// Problems in one listing file, one line each.
List<String> checkListing(String app, List<String> lines) {
  final problems = <String>[];
  final seen = <String>{};
  String? section; // locale of the current language section
  var fields = 0;
  var hasDescription = false;
  StringBuffer? description;

  void endDescription() {
    if (description == null) return;
    final text = description.toString().trim();
    final n = text.runes.length;
    if (n < 200) {
      problems.add('$app [$section]: description is too short ($n chars)');
    } else if (n > descriptionLimit) {
      problems.add(
        '$app [$section]: description is $n chars (limit $descriptionLimit)',
      );
    }
    description = null;
  }

  void endSection() {
    endDescription();
    if (section != null) {
      if (fields == 0) problems.add('$app [$section]: no limited fields');
      if (!hasDescription) problems.add('$app [$section]: no description');
    }
  }

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final where = '$app:${i + 1}';
    if (_placeholder.hasMatch(line)) {
      problems.add(
        '$where: placeholder left: ${_placeholder.firstMatch(line)![0]}',
      );
    }
    final heading = _heading.firstMatch(line);
    if (heading != null) {
      endSection();
      final locale = _locale.firstMatch(heading[1]!)?[1];
      section = locale;
      fields = 0;
      hasDescription = false;
      if (locale != null && !seen.add(locale)) {
        problems.add('$where: second "$locale" section');
      }
      continue;
    }
    if (section == null) continue; // notes outside language sections

    final limited = _limitLine.firstMatch(line);
    if (limited != null) {
      endDescription();
      fields++;
      final label = limited[1]!.trim();
      final limit = int.parse(limited[2]!);
      final value = limited[3]!.trim();
      final n = value.runes.length;
      if (value.isEmpty) {
        problems.add('$where: "$label" is empty');
      } else if (n > limit) {
        problems.add('$where: "$label" is $n chars (limit $limit): $value');
      }
      if (label.toLowerCase().startsWith('keywords') ||
          label.toLowerCase().startsWith('anahtar')) {
        final words = value.split(',').map((w) => w.trim().toLowerCase());
        final dupes = <String>{};
        final all = <String>{};
        for (final w in words) {
          if (!all.add(w)) dupes.add(w);
        }
        if (dupes.isNotEmpty) {
          problems.add('$where: repeated keywords: ${dupes.join(', ')}');
        }
        if (value.contains(', ')) {
          problems.add(
            '$where: keywords waste characters on spaces after commas',
          );
        }
      }
      continue;
    }
    final label = _labelLine.firstMatch(line);
    if (label != null) {
      endDescription();
      // The first unlimited label of a section is its full description;
      // later ones (screenshot captions…) are notes.
      if (!hasDescription) {
        hasDescription = true;
        description = StringBuffer();
      }
      continue;
    }
    if (line.trim() == '---') {
      endDescription();
      continue;
    }
    description?.writeln(line);
  }
  endSection();

  for (final locale in requiredLocales) {
    if (!seen.contains(locale)) {
      problems.add('$app: no "$locale" section');
    }
  }
  return problems;
}

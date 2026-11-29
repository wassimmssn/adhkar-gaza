// scripts/update_sw_version.dart
// Auto-increments version in pubspec.yaml and updates offline_worker.js CACHE_NAME

import 'dart:io';

void main() {
  final newVersion = _bumpPubspecVersion();
  _updateSwCacheName(newVersion);
}

String _bumpPubspecVersion() {
  final pubspecFile = File('pubspec.yaml');
  if (!pubspecFile.existsSync()) {
    stderr.writeln('Error: pubspec.yaml not found.');
    exit(1);
  }

  final lines = pubspecFile.readAsLinesSync();
  final idx = lines.indexWhere((l) => l.trim().startsWith('version:'));
  if (idx == -1) {
    stderr.writeln('Error: No version line found in pubspec.yaml');
    exit(1);
  }

  final currentVersion = lines[idx].split(':').last.trim();
  final parts = currentVersion.split('+');
  final buildNumber = parts.length > 1 ? (int.tryParse(parts[1]) ?? 1) : 1;
  final newVersion = '${parts[0]}+${buildNumber + 1}';

  lines[idx] = 'version: $newVersion';
  pubspecFile.writeAsStringSync(lines.join('\n'));
  stdout.writeln('✅ Version bumped: $currentVersion -> $newVersion');
  return newVersion;
}

void _updateSwCacheName(String newVersion) {
  final swFile = File('web/offline_worker.js');
  if (!swFile.existsSync()) {
    stderr.writeln('Error: web/offline_worker.js not found.');
    exit(1);
  }

  final swContent = swFile.readAsStringSync();
  final cacheName = 'flutter-app-cache-v$newVersion';
  final updated = swContent.replaceFirst(
    RegExp(r"const CACHE_NAME = '[^']*';"),
    "const CACHE_NAME = '$cacheName';",
  );

  swFile.writeAsStringSync(updated);
  stdout.writeln('✅ CACHE_NAME updated to: $cacheName');
}

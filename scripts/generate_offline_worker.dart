// scripts/generate_offline_worker.dart
// Generates a fully functional Service Worker to replace Flutter's deprecated dummy worker.

import 'dart:io';
import 'sw_template.dart';

String _readPubspecVersion() {
  final pubspecFile = File('pubspec.yaml');
  if (!pubspecFile.existsSync()) return '1.0.0';
  for (final line in pubspecFile.readAsLinesSync()) {
    if (line.trim().startsWith('version:')) {
      return line.split(':').last.trim();
    }
  }
  return '1.0.0';
}

bool _shouldSkipResource(String relativePath) {
  return relativePath.endsWith('/flutter_service_worker.js') ||
      relativePath.endsWith('.map') ||
      relativePath.endsWith('_headers') ||
      relativePath.endsWith('/robots.txt') ||
      relativePath.endsWith('/sitemap.xml') ||
      relativePath.split('/').last.startsWith('.');
}

List<String> _collectBuildResources(Directory buildDir) {
  final filesToCache = <String>['/', '/index.html', '/manifest.json', '/favicon.png', '/icons/Icon-512.png', '/icons/Icon-192.png'];
  for (final entity in buildDir.listSync(recursive: true)) {
    if (entity is! File) continue;
    final relativePath = entity.path.replaceFirst(buildDir.path, '').replaceAll(r'\', '/');
    if (_shouldSkipResource(relativePath) || filesToCache.contains(relativePath)) continue;
    filesToCache.add(relativePath);
  }
  return filesToCache;
}

void main() async {
  final buildDir = Directory('build/web');
  if (!buildDir.existsSync()) {
    stderr.writeln('Error: build/web directory not found. Run flutter build web first.');
    exit(1);
  }

  final version = _readPubspecVersion();
  final cacheName = 'adhkar-gaza-v$version-${DateTime.now().millisecondsSinceEpoch}';
  final filesToCache = _collectBuildResources(buildDir);
  final swContent = buildServiceWorkerScript(cacheName, filesToCache);

  await File('build/web/flutter_service_worker.js').writeAsString(swContent);
  stdout.writeln(
    '✅ Generated Custom Offline Service Worker with ${filesToCache.length} resources. Cache ID: $cacheName',
  );
}

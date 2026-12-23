import 'dart:io';

import 'package:path/path.dart' as p;

class FileSafetyUtils {
  FileSafetyUtils._();

  /// Sanitizes a file name against path traversal (`../`, `/`, `\`) and
  /// control characters, always returning a safe basename.
  static String sanitizeFileName(String rawName, {String fallback = 'arquivo'}) {
    var cleaned = rawName
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '')
        .replaceAll('..', '')
        .replaceAll('/', '_')
        .replaceAll('\\', '_');
    cleaned = p.basename(cleaned).trim();
    cleaned = cleaned.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') {
      return fallback;
    }
    return cleaned;
  }

  /// Removes stale temporary exported/share files matching SaniBov prefixes
  /// inside [dir]. Only deletes files older than [minAge] (or `sanibov_tmp_*`)
  /// so recently created/in-use files are never removed.
  static Future<int> cleanupTemporaryExports(
    Directory dir, {
    Duration minAge = const Duration(hours: 24),
  }) async {
    if (!await dir.exists()) return 0;
    final cutoff = DateTime.now().subtract(minAge);
    var removed = 0;
    await for (final entity in dir.list()) {
      if (entity is File) {
        final name = p.basename(entity.path);
        final isTmp = name.startsWith('sanibov_tmp_');
        final isExport = (name.startsWith('sanibov_relatorio_') &&
                (name.endsWith('.pdf') || name.endsWith('.html'))) ||
            (name.startsWith('sanibov_animais_') && name.endsWith('.csv')) ||
            (name.startsWith('sanibov_eventos_') && name.endsWith('.csv'));
        if (isTmp || isExport) {
          try {
            if (!isTmp) {
              final modified = await entity.lastModified();
              if (modified.isAfter(cutoff)) continue;
            }
            await entity.delete();
            removed++;
          } catch (_) {}
        }
      }
    }
    return removed;
  }
}

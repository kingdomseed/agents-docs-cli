import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

class ManifestEntry {
  const ManifestEntry({
    required this.sha,
    required this.size,
    required this.source,
  });

  final String sha;
  final int size;
  final String source;

  Map<String, Object?> toJson() => {'sha': sha, 'size': size, 'source': source};

  static ManifestEntry fromJson(Map<String, Object?> json) => ManifestEntry(
    sha: json['sha']! as String,
    size: (json['size'] as num?)?.toInt() ?? 0,
    source: json['source']! as String,
  );
}

Future<Map<String, ManifestEntry>> loadManifest(File file) async {
  if (!file.existsSync()) {
    return {};
  }

  final content = await file.readAsString();
  if (content.trim().isEmpty) {
    return {};
  }

  try {
    final decoded = jsonDecode(content) as Map<String, Object?>;
    return decoded.map((key, value) {
      final entryJson = value as Map<String, Object?>;
      return MapEntry(key, ManifestEntry.fromJson(entryJson));
    });
  } on FormatException {
    return {};
  }
}

Future<void> saveManifest(
  File file,
  Map<String, ManifestEntry> manifest,
) async {
  await file.parent.create(recursive: true);
  final tempFile = File('${file.path}.tmp');
  final encoded = const JsonEncoder.withIndent(
    '  ',
  ).convert(manifest.map((key, value) => MapEntry(key, value.toJson())));

  await tempFile.writeAsString('$encoded\n');
  if (file.existsSync()) {
    await file.delete();
  }
  await tempFile.rename(file.path);
}

bool shouldSkipDownload({
  required Directory docsDir,
  required Map<String, ManifestEntry> manifest,
  required String localRelativePath,
  required String remoteSha,
}) {
  final cached = manifest[localRelativePath];
  if (cached == null || cached.sha != remoteSha) {
    return false;
  }

  return File(p.join(docsDir.path, localRelativePath)).existsSync();
}

import 'dart:io';

import 'package:agents_docs_cli/src/manifest/manifest_store.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test(
    'skips unchanged files when manifest sha matches and file exists',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'manifest_store_test',
      );
      addTearDown(() async {
        await tempDir.delete(recursive: true);
      });

      final docsDir = Directory(p.join(tempDir.path, '.docs'));
      await Directory(p.join(docsDir.path, 'flutter')).create(recursive: true);
      await File(
        p.join(docsDir.path, 'flutter', 'llms.txt'),
      ).writeAsString('x');

      final manifest = <String, ManifestEntry>{
        'flutter/llms.txt': const ManifestEntry(
          sha: 'abc123',
          size: 1,
          source: 'flutter/website/src/content/llms.txt',
        ),
      };

      expect(
        shouldSkipDownload(
          docsDir: docsDir,
          manifest: manifest,
          localRelativePath: 'flutter/llms.txt',
          remoteSha: 'abc123',
        ),
        isTrue,
      );
    },
  );

  test('returns an empty manifest when the file is malformed', () async {
    final tempDir = await Directory.systemTemp.createTemp(
      'manifest_store_broken_test',
    );
    addTearDown(() async {
      await tempDir.delete(recursive: true);
    });

    final manifestFile = File(p.join(tempDir.path, '.manifest.json'));
    await manifestFile.writeAsString('{not valid json');

    expect(await loadManifest(manifestFile), isEmpty);
  });
}

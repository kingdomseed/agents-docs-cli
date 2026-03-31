import 'dart:io';

import 'package:agents_docs_cli/src/index/index_builder.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test('builds the current pipe-delimited docs index', () async {
    final tempDir = await Directory.systemTemp.createTemp('index_builder_test');
    addTearDown(() async {
      await tempDir.delete(recursive: true);
    });

    final docsDir = Directory(p.join(tempDir.path, '.docs'));
    await Directory(p.join(docsDir.path, 'flutter')).create(recursive: true);
    await Directory(
      p.join(docsDir.path, 'dart', 'language'),
    ).create(recursive: true);

    await File(p.join(docsDir.path, 'flutter', 'llms.txt')).writeAsString('x');
    await File(
      p.join(docsDir.path, 'dart', 'language', 'patterns.md'),
    ).writeAsString('x');

    const expected =
        '''> Local docs in `.docs/`. Run `agents_docs_cli` to refresh.
> IMPORTANT: Read from .docs/ BEFORE relying on training data for these packages.

[dart]|root:.docs/dart
|language/patterns.md

[flutter]|root:.docs/flutter
|llms.txt''';

    expect(buildDocsIndex(docsDir), expected);
  });
}

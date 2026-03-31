import 'dart:io';

import 'package:path/path.dart' as p;

String buildDocsIndex(Directory docsDir) {
  final buffer = StringBuffer()
    ..writeln('> Local docs in `.docs/`. Run `agents_docs_cli` to refresh.')
    ..writeln(
      '> IMPORTANT: Read from .docs/ BEFORE relying on training data for these packages.',
    )
    ..writeln();

  if (!docsDir.existsSync()) {
    return buffer.toString().trimRight();
  }

  final packageDirs = docsDir.listSync().whereType<Directory>().toList()
    ..sort((a, b) => p.basename(a.path).compareTo(p.basename(b.path)));

  for (final packageDir in packageDirs) {
    final packageName = p.basename(packageDir.path);
    final files =
        packageDir
            .listSync(recursive: true)
            .whereType<File>()
            .map((file) => p.relative(file.path, from: packageDir.path))
            .toList()
          ..sort();

    if (files.isEmpty) {
      continue;
    }

    buffer.writeln('[$packageName]|root:.docs/$packageName');
    for (final file in files) {
      buffer.writeln('|${p.posix.normalize(file)}');
    }
    buffer.writeln();
  }

  return buffer.toString().trimRight();
}

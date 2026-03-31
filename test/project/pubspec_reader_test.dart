import 'dart:io';

import 'package:agents_docs_cli/src/project/pubspec_reader.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test('reads normalized dependency versions from pubspec.yaml', () async {
    final tempDir = await Directory.systemTemp.createTemp(
      'pubspec_reader_test',
    );
    addTearDown(() async {
      await tempDir.delete(recursive: true);
    });

    final pubspecFile = File(p.join(tempDir.path, 'pubspec.yaml'));
    await pubspecFile.writeAsString('''name: demo
dependencies:
  flutter_riverpod: ^3.0.0
  freezed_annotation: '>=3.1.0 <4.0.0'
  go_router:
    version: ^17.0.0
''');

    final versions = await readDependencyVersions(pubspecFile);

    expect(versions['flutter_riverpod'], '3.0.0');
    expect(versions['freezed_annotation'], '3.1.0');
    expect(versions['go_router'], '17.0.0');
  });
}

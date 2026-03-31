import 'dart:io';

import 'package:agents_docs_cli/src/fetch/github_client.dart';
import 'package:agents_docs_cli/src/project/pubspec_reader.dart';
import 'package:agents_docs_cli/src/resolution/ref_resolver.dart';
import 'package:agents_docs_cli/src/sources/source.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test(
    'resolves dependency tag-prefix refs from the exact local dependency version',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'ref_resolver_test',
      );
      addTearDown(() async {
        await tempDir.delete(recursive: true);
      });

      final pubspecFile = File(p.join(tempDir.path, 'pubspec.yaml'));
      await pubspecFile.writeAsString('''name: demo
dependencies:
  flutter_riverpod: ^3.0.0
''');

      final source = DocsSource(
        name: 'riverpod',
        repo: 'rrousselGit/riverpod',
        localDir: 'riverpod/docs',
        refStrategy: RefStrategy.dependencyTagPrefix,
        dependencyName: 'flutter_riverpod',
        tagPrefix: 'riverpod-v',
        pathGroups: const [
          SourcePathGroup(
            path: 'website/docs',
            kind: SourcePathKind.directory,
            stripPrefix: 'website/docs',
          ),
        ],
      );

      final resolvedRef = await resolveSourceRef(
        source: source,
        projectDir: tempDir,
        githubClient: _FakeGithubClient(),
        pubspecReader: readDependencyVersions,
      );

      expect(resolvedRef, 'riverpod-v3.0.0');
    },
  );
}

class _FakeGithubClient implements GithubClient {
  @override
  Future<String> downloadText({
    required String repo,
    required String path,
    required String ref,
  }) async => throw UnimplementedError();

  @override
  Future<List<RemoteFile>> listFiles({
    required String repo,
    required String path,
    required String ref,
  }) async => throw UnimplementedError();

  @override
  Future<List<String>> listTagRefs({required String repo}) async => [
    'refs/tags/riverpod-v2.0.0',
    'refs/tags/riverpod-v3.0.0',
    'refs/tags/riverpod-v3.0.1',
  ];
}

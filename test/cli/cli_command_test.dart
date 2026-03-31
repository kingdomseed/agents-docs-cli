import 'dart:io';

import 'package:agents_docs_cli/src/cli/command.dart';
import 'package:agents_docs_cli/src/fetch/github_client.dart';
import 'package:agents_docs_cli/src/sources/source.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test('runs sync for a selected built-in source and target file', () async {
    final projectDir = await Directory.systemTemp.createTemp(
      'cli_command_test',
    );
    addTearDown(() async {
      await projectDir.delete(recursive: true);
    });

    final targetFile = File(p.join(projectDir.path, 'AGENTS.md'));
    await targetFile.writeAsString('''# Test

<!-- BEGIN_DOCS_INDEX -->
old
<!-- END_DOCS_INDEX -->
''');

    final source = DocsSource(
      name: 'flutter',
      repo: 'flutter/website',
      localDir: 'flutter',
      ref: 'main',
      pathGroups: const [
        SourcePathGroup(
          path: 'src/content/llms.txt',
          kind: SourcePathKind.file,
          stripPrefix: 'src/content',
        ),
      ],
    );

    final exitCode = await runCli(
      ['--target', 'AGENTS.md', '--only=flutter'],
      currentDirectory: projectDir,
      githubClient: _FakeGithubClient(),
      availableSources: [source],
    );

    expect(exitCode, 0);
    expect(
      File(
        p.join(projectDir.path, '.docs', 'flutter', 'llms.txt'),
      ).existsSync(),
      isTrue,
    );
  });
}

class _FakeGithubClient implements GithubClient {
  @override
  Future<List<String>> listTagRefs({required String repo}) async => const [];

  @override
  Future<String> downloadText({
    required String repo,
    required String path,
    required String ref,
  }) async => 'abc';

  @override
  Future<List<RemoteFile>> listFiles({
    required String repo,
    required String path,
    required String ref,
  }) async => const [
    RemoteFile(path: 'src/content/llms.txt', sha: 'sha-1', size: 3),
  ];
}

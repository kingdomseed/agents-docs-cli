import 'dart:io';

import 'package:agents_docs_cli/src/cli/run.dart';
import 'package:agents_docs_cli/src/fetch/github_client.dart';
import 'package:agents_docs_cli/src/sources/source.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test('downloads one built-in source and patches AGENTS.md', () async {
    final projectDir = await Directory.systemTemp.createTemp('run_test');
    addTearDown(() async {
      await projectDir.delete(recursive: true);
    });

    final targetFile = File(p.join(projectDir.path, 'AGENTS.md'));
    await targetFile.writeAsString('''# Test

<!-- BEGIN_DOCS_INDEX -->
old
<!-- END_DOCS_INDEX -->
''');

    final githubClient = FakeGithubClient(
      listedFiles: [
        const RemoteFile(path: 'src/content/llms.txt', sha: 'sha-1', size: 3),
      ],
      fileContents: {'src/content/llms.txt': 'abc'},
    );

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

    final result = await runSync(
      projectDir: projectDir,
      sources: [source],
      githubClient: githubClient,
      targetFiles: [targetFile],
    );

    expect(result.downloadedCount, 1);
    expect(result.skippedCount, 0);
    expect(
      File(
        p.join(projectDir.path, '.docs', 'flutter', 'llms.txt'),
      ).readAsStringSync(),
      'abc',
    );
    expect(
      File(p.join(projectDir.path, '.docs', '.manifest.json')).existsSync(),
      isTrue,
    );
    expect(
      targetFile.readAsStringSync(),
      contains('[flutter]|root:.docs/flutter'),
    );
    expect(targetFile.readAsStringSync(), contains('|llms.txt'));
  });

  test('maps directory path groups and filters non-doc files', () async {
    final projectDir = await Directory.systemTemp.createTemp('run_dir_test');
    addTearDown(() async {
      await projectDir.delete(recursive: true);
    });

    final targetFile = File(p.join(projectDir.path, 'AGENTS.md'));
    await targetFile.writeAsString('''# Test

<!-- BEGIN_DOCS_INDEX -->
old
<!-- END_DOCS_INDEX -->
''');

    final githubClient = FakeGithubClient(
      listedFiles: [
        const RemoteFile(
          path: 'website/docs/introduction/getting_started.mdx',
          sha: 'sha-doc',
          size: 3,
        ),
        const RemoteFile(
          path: 'website/docs/assets/logo.png',
          sha: 'sha-image',
          size: 5,
        ),
      ],
      fileContents: {
        'website/docs/introduction/getting_started.mdx': 'doc',
        'website/docs/assets/logo.png': 'image',
      },
    );

    final source = DocsSource(
      name: 'riverpod',
      repo: 'rrousselGit/riverpod',
      localDir: 'riverpod/docs',
      ref: 'riverpod-v3.0.0',
      pathGroups: const [
        SourcePathGroup(
          path: 'website/docs',
          kind: SourcePathKind.directory,
          stripPrefix: 'website/docs',
          includeExtensions: ['.mdx', '.md'],
        ),
      ],
    );

    await runSync(
      projectDir: projectDir,
      sources: [source],
      githubClient: githubClient,
      targetFiles: [targetFile],
    );

    expect(
      File(
        p.join(
          projectDir.path,
          '.docs',
          'riverpod',
          'docs',
          'introduction',
          'getting_started.mdx',
        ),
      ).existsSync(),
      isTrue,
    );
    expect(
      File(
        p.join(
          projectDir.path,
          '.docs',
          'riverpod',
          'docs',
          'assets',
          'logo.png',
        ),
      ).existsSync(),
      isFalse,
    );
  });

  test('removes stale files for the selected source on rerun', () async {
    final projectDir = await Directory.systemTemp.createTemp(
      'run_cleanup_test',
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
      name: 'dart',
      repo: 'dart-lang/site-www',
      localDir: 'dart',
      ref: 'main',
      pathGroups: const [
        SourcePathGroup(
          path: 'src/content/language',
          kind: SourcePathKind.directory,
          stripPrefix: 'src/content',
          includeExtensions: ['.md'],
        ),
      ],
    );

    final firstClient = FakeGithubClient(
      listedFiles: [
        const RemoteFile(
          path: 'src/content/language/patterns.md',
          sha: 'sha-patterns',
          size: 3,
        ),
        const RemoteFile(
          path: 'src/content/language/records.md',
          sha: 'sha-records',
          size: 3,
        ),
      ],
      fileContents: {
        'src/content/language/patterns.md': 'patterns',
        'src/content/language/records.md': 'records',
      },
    );

    await runSync(
      projectDir: projectDir,
      sources: [source],
      githubClient: firstClient,
      targetFiles: [targetFile],
    );

    final secondClient = FakeGithubClient(
      listedFiles: [
        const RemoteFile(
          path: 'src/content/language/patterns.md',
          sha: 'sha-patterns',
          size: 3,
        ),
      ],
      fileContents: {'src/content/language/patterns.md': 'patterns'},
    );

    await runSync(
      projectDir: projectDir,
      sources: [source],
      githubClient: secondClient,
      targetFiles: [targetFile],
    );

    expect(
      File(
        p.join(projectDir.path, '.docs', 'dart', 'language', 'records.md'),
      ).existsSync(),
      isFalse,
    );
    expect(
      targetFile.readAsStringSync(),
      isNot(contains('|language/records.md')),
    );
  });
}

class FakeGithubClient implements GithubClient {
  FakeGithubClient({required this.listedFiles, required this.fileContents});

  final List<RemoteFile> listedFiles;
  final Map<String, String> fileContents;

  @override
  Future<List<String>> listTagRefs({required String repo}) async => const [];

  @override
  Future<List<RemoteFile>> listFiles({
    required String repo,
    required String path,
    required String ref,
  }) async => listedFiles;

  @override
  Future<String> downloadText({
    required String repo,
    required String path,
    required String ref,
  }) async => fileContents[path]!;
}

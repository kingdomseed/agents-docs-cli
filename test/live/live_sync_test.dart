import 'dart:io';

import 'package:agents_docs_cli/src/cli/run.dart';
import 'package:agents_docs_cli/src/fetch/github_http_client.dart';
import 'package:agents_docs_cli/src/sources/source.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final runLiveTests =
      Platform.environment['AGENTS_DOCS_RUN_LIVE_TESTS'] == '1';

  test(
    'downloads multiple real docs sources and explicit version refs',
    () async {
      final cases = [
        (
          source: const DocsSource(
            name: 'flutter',
            repo: 'flutter/website',
            localDir: 'flutter',
            ref: 'main',
            pathGroups: [
              SourcePathGroup(
                path: 'src/content/llms.txt',
                kind: SourcePathKind.file,
                stripPrefix: 'src/content',
              ),
            ],
          ),
          expectedRelativePath: 'flutter/llms.txt',
          pubspecContent: null,
        ),
        (
          source: const DocsSource(
            name: 'dart',
            repo: 'dart-lang/site-www',
            localDir: 'dart',
            ref: 'main',
            pathGroups: [
              SourcePathGroup(
                path: 'src/content/language/patterns.md',
                kind: SourcePathKind.file,
                stripPrefix: 'src/content',
              ),
            ],
          ),
          expectedRelativePath: 'dart/language/patterns.md',
          pubspecContent: null,
        ),
        (
          source: const DocsSource(
            name: 'riverpod',
            repo: 'rrousselGit/riverpod',
            localDir: 'riverpod/docs',
            refStrategy: RefStrategy.dependencyTagPrefix,
            dependencyName: 'flutter_riverpod',
            tagPrefix: 'riverpod-v',
            pathGroups: [
              SourcePathGroup(
                path: 'website/docs',
                kind: SourcePathKind.directory,
                stripPrefix: 'website/docs',
                includeExtensions: ['.mdx', '.md', '.dart'],
              ),
            ],
          ),
          expectedRelativePath:
              'riverpod/docs/introduction/getting_started.mdx',
          pubspecContent: '''name: live_demo
dependencies:
  flutter_riverpod: ^3.0.0
''',
        ),
      ];

      for (final testCase in cases) {
        final projectDir = await Directory.systemTemp.createTemp(
          'live_sync_test',
        );
        addTearDown(() async {
          await projectDir.delete(recursive: true);
        });

        final targetFile = File(p.join(projectDir.path, 'AGENTS.md'));
        final pubspecContent = testCase.pubspecContent;
        if (pubspecContent != null) {
          await File(
            p.join(projectDir.path, 'pubspec.yaml'),
          ).writeAsString(pubspecContent);
        }
        await targetFile.writeAsString('''# Test

<!-- BEGIN_DOCS_INDEX -->
old
<!-- END_DOCS_INDEX -->
''');

        final result = await runSync(
          projectDir: projectDir,
          sources: [testCase.source],
          githubClient: GithubHttpClient(),
          targetFiles: [targetFile],
        );

        expect(result.downloadedCount, greaterThan(0));
        expect(
          File(
            p.join(projectDir.path, '.docs', testCase.expectedRelativePath),
          ).existsSync(),
          isTrue,
          reason:
              '${testCase.source.name} missing ${testCase.expectedRelativePath}',
        );
      }
    },
    skip: runLiveTests ? false : 'Set AGENTS_DOCS_RUN_LIVE_TESTS=1 to enable.',
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

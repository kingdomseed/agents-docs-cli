import 'package:agents_docs_cli/src/sources/source.dart';

const builtInSources = [
  DocsSource(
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
  DocsSource(
    name: 'freezed',
    repo: 'rrousselGit/freezed',
    localDir: 'freezed',
    ref: 'master',
    pathGroups: [
      SourcePathGroup(
        path: 'packages/freezed/README.md',
        kind: SourcePathKind.file,
        stripPrefix: 'packages/freezed',
      ),
      SourcePathGroup(
        path: 'packages/freezed/migration_guide.md',
        kind: SourcePathKind.file,
        stripPrefix: 'packages/freezed',
      ),
      SourcePathGroup(
        path: 'packages/freezed/CHANGELOG.md',
        kind: SourcePathKind.file,
        stripPrefix: 'packages/freezed',
      ),
    ],
  ),
  DocsSource(
    name: 'go_router',
    repo: 'flutter/packages',
    localDir: 'go_router',
    ref: 'main',
    pathGroups: [
      SourcePathGroup(
        path: 'packages/go_router/doc',
        kind: SourcePathKind.directory,
        stripPrefix: 'packages/go_router',
      ),
      SourcePathGroup(
        path: 'packages/go_router/README.md',
        kind: SourcePathKind.file,
        stripPrefix: 'packages/go_router',
      ),
    ],
  ),
  DocsSource(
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
  DocsSource(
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
      SourcePathGroup(
        path: 'src/content/language/records.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
      SourcePathGroup(
        path: 'src/content/language/class-modifiers.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
      SourcePathGroup(
        path: 'src/content/language/class-modifiers-for-apis.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
      SourcePathGroup(
        path: 'src/content/language/extension-types.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
      SourcePathGroup(
        path: 'src/content/language/dot-shorthands.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
      SourcePathGroup(
        path: 'src/content/language/branches.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
      SourcePathGroup(
        path: 'src/content/language/collections.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
      SourcePathGroup(
        path: 'src/content/effective-dart/design.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
      SourcePathGroup(
        path: 'src/content/effective-dart/style.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
      SourcePathGroup(
        path: 'src/content/effective-dart/usage.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
      SourcePathGroup(
        path: 'src/content/effective-dart/documentation.md',
        kind: SourcePathKind.file,
        stripPrefix: 'src/content',
      ),
    ],
  ),
];

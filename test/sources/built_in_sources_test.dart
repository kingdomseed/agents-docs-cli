import 'package:agents_docs_cli/src/sources/built_in_sources.dart';
import 'package:agents_docs_cli/src/sources/source.dart';
import 'package:test/test.dart';

void main() {
  test('includes flutter llms source as a fixed-ref built-in', () {
    final flutterSource = builtInSources.singleWhere(
      (source) => source.name == 'flutter',
    );

    expect(flutterSource.repo, 'flutter/website');
    expect(flutterSource.ref, 'main');
    expect(flutterSource.localDir, 'flutter');
    expect(flutterSource.pathGroups, hasLength(1));
    expect(flutterSource.pathGroups.single.path, 'src/content/llms.txt');
    expect(flutterSource.pathGroups.single.kind, SourcePathKind.file);
    expect(flutterSource.pathGroups.single.stripPrefix, 'src/content');
  });

  test('includes the current core Flutter and Dart docs source set', () {
    expect(
      builtInSources.map((source) => source.name),
      containsAll(['riverpod', 'freezed', 'go_router', 'flutter', 'dart']),
    );

    final riverpodSource = builtInSources.singleWhere(
      (source) => source.name == 'riverpod',
    );

    expect(riverpodSource.pathGroups.single.path, 'website/docs');
    expect(riverpodSource.pathGroups.single.kind, SourcePathKind.directory);
    expect(riverpodSource.pathGroups.single.includeExtensions, [
      '.mdx',
      '.md',
      '.dart',
    ]);
  });
}

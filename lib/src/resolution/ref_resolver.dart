import 'dart:io';

import 'package:agents_docs_cli/src/fetch/github_client.dart';
import 'package:agents_docs_cli/src/sources/source.dart';

typedef PubspecVersionReader = Future<Map<String, String>> Function(File file);

Future<String> resolveSourceRef({
  required DocsSource source,
  required Directory projectDir,
  required GithubClient githubClient,
  required PubspecVersionReader pubspecReader,
}) async {
  switch (source.refStrategy) {
    case RefStrategy.fixedRef:
      final ref = source.ref;
      if (ref == null || ref.isEmpty) {
        throw StateError('Fixed-ref source ${source.name} is missing ref');
      }
      return ref;
    case RefStrategy.dependencyTagPrefix:
      final dependencyName = source.dependencyName;
      final tagPrefix = source.tagPrefix;
      if (dependencyName == null || tagPrefix == null) {
        throw StateError(
          'Dependency tag-prefix source ${source.name} is incomplete',
        );
      }

      final versions = await pubspecReader(
        File('${projectDir.path}/pubspec.yaml'),
      );
      final dependencyVersion = versions[dependencyName];
      if (dependencyVersion == null) {
        throw StateError(
          'Dependency $dependencyName not found in pubspec.yaml',
        );
      }

      final expectedTag = '$tagPrefix$dependencyVersion';
      final tagRefs = await githubClient.listTagRefs(repo: source.repo);
      final exactTagExists = tagRefs.any(
        (tagRef) => tagRef == 'refs/tags/$expectedTag',
      );

      if (exactTagExists) {
        return expectedTag;
      }

      return expectedTag;
  }
}

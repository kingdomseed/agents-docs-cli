import 'dart:io';

import 'package:agents_docs_cli/src/fetch/github_client.dart';
import 'package:agents_docs_cli/src/index/index_builder.dart';
import 'package:agents_docs_cli/src/index/target_patcher.dart';
import 'package:agents_docs_cli/src/manifest/manifest_store.dart';
import 'package:agents_docs_cli/src/project/pubspec_reader.dart';
import 'package:agents_docs_cli/src/resolution/ref_resolver.dart';
import 'package:agents_docs_cli/src/sources/source.dart';
import 'package:path/path.dart' as p;

class SyncResult {
  const SyncResult({required this.downloadedCount, required this.skippedCount});

  final int downloadedCount;
  final int skippedCount;
}

Future<SyncResult> runSync({
  required Directory projectDir,
  required List<DocsSource> sources,
  required GithubClient githubClient,
  required List<File> targetFiles,
}) async {
  final docsDir = Directory(p.join(projectDir.path, '.docs'));
  await docsDir.create(recursive: true);

  final manifestFile = File(p.join(docsDir.path, '.manifest.json'));
  final manifest = await loadManifest(manifestFile);

  var downloadedCount = 0;
  var skippedCount = 0;

  for (final source in sources) {
    final ref = await resolveSourceRef(
      source: source,
      projectDir: projectDir,
      githubClient: githubClient,
      pubspecReader: readDependencyVersions,
    );
    final seenLocalPaths = <String>{};

    for (final pathGroup in source.pathGroups) {
      final remoteFiles = await githubClient.listFiles(
        repo: source.repo,
        path: pathGroup.path,
        ref: ref,
      );
      final filteredRemoteFiles = pathGroup.includeExtensions.isEmpty
          ? remoteFiles
          : remoteFiles.where((remoteFile) {
              return pathGroup.includeExtensions.any(remoteFile.path.endsWith);
            }).toList();

      for (final remoteFile in filteredRemoteFiles) {
        final localRelativePath = _mapLocalRelativePath(
          source: source,
          pathGroup: pathGroup,
          remotePath: remoteFile.path,
        );
        seenLocalPaths.add(localRelativePath);

        if (shouldSkipDownload(
          docsDir: docsDir,
          manifest: manifest,
          localRelativePath: localRelativePath,
          remoteSha: remoteFile.sha,
        )) {
          skippedCount++;
          continue;
        }

        final localFile = File(p.join(docsDir.path, localRelativePath));
        await localFile.parent.create(recursive: true);
        final content = await githubClient.downloadText(
          repo: source.repo,
          path: remoteFile.path,
          ref: ref,
        );
        await localFile.writeAsString(content);

        manifest[localRelativePath] = ManifestEntry(
          sha: remoteFile.sha,
          size: remoteFile.size,
          source: '${source.repo}/${remoteFile.path}',
        );
        downloadedCount++;
      }
    }

    await _removeStaleSourceFiles(
      docsDir: docsDir,
      manifest: manifest,
      source: source,
      seenLocalPaths: seenLocalPaths,
    );
  }

  await saveManifest(manifestFile, manifest);
  final index = buildDocsIndex(docsDir);
  for (final targetFile in targetFiles) {
    final originalContent = await targetFile.readAsString();
    final patchedContent = patchTargetContent(
      originalContent: originalContent,
      indexContent: index,
    );
    await targetFile.writeAsString(patchedContent);
  }

  return SyncResult(
    downloadedCount: downloadedCount,
    skippedCount: skippedCount,
  );
}

String _mapLocalRelativePath({
  required DocsSource source,
  required SourcePathGroup pathGroup,
  required String remotePath,
}) {
  final normalizedRemotePath = p.posix.normalize(remotePath);
  final stripPrefix = pathGroup.stripPrefix == null
      ? null
      : p.posix.normalize(pathGroup.stripPrefix!);

  final strippedPath =
      stripPrefix != null && normalizedRemotePath.startsWith('$stripPrefix/')
      ? normalizedRemotePath.substring(stripPrefix.length + 1)
      : normalizedRemotePath;

  return p.posix.join(source.localDir, strippedPath);
}

Future<void> _removeStaleSourceFiles({
  required Directory docsDir,
  required Map<String, ManifestEntry> manifest,
  required DocsSource source,
  required Set<String> seenLocalPaths,
}) async {
  final stalePaths = manifest.keys
      .where(
        (path) =>
            path == source.localDir || path.startsWith('${source.localDir}/'),
      )
      .where((path) => !seenLocalPaths.contains(path))
      .toList();

  for (final stalePath in stalePaths) {
    final file = File(p.join(docsDir.path, stalePath));
    if (file.existsSync()) {
      await file.delete();
    }
    manifest.remove(stalePath);
  }
}

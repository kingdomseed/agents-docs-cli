import 'dart:io';

import 'package:agents_docs_cli/src/cli/run.dart';
import 'package:agents_docs_cli/src/fetch/github_client.dart';
import 'package:agents_docs_cli/src/sources/built_in_sources.dart';
import 'package:agents_docs_cli/src/sources/source.dart';
import 'package:args/args.dart';
import 'package:path/path.dart' as p;

Future<int> runCli(
  List<String> arguments, {
  required Directory currentDirectory,
  required GithubClient githubClient,
  List<DocsSource> availableSources = builtInSources,
}) async {
  final parser = ArgParser()
    ..addOption('target')
    ..addOption('only');

  final argResults = parser.parse(arguments);
  final targetPath = argResults.option('target');
  if (targetPath == null || targetPath.isEmpty) {
    return 64;
  }

  final only = argResults.option('only');
  final sources = only == null
      ? availableSources
      : availableSources.where((source) => source.name == only).toList();

  if (sources.isEmpty) {
    return 64;
  }

  await runSync(
    projectDir: currentDirectory,
    sources: sources,
    githubClient: githubClient,
    targetFiles: [File(p.join(currentDirectory.path, targetPath))],
  );

  return 0;
}

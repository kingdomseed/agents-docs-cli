import 'dart:io';

import 'package:agents_docs_cli/src/cli/command.dart';
import 'package:agents_docs_cli/src/fetch/github_http_client.dart';

Future<void> main(List<String> arguments) async {
  final exitCode = await runCli(
    arguments,
    currentDirectory: Directory.current,
    githubClient: GithubHttpClient(),
  );

  if (exitCode != 0) {
    exit(exitCode);
  }
}

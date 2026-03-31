class RemoteFile {
  const RemoteFile({required this.path, required this.sha, required this.size});

  final String path;
  final String sha;
  final int size;
}

abstract class GithubClient {
  Future<List<String>> listTagRefs({required String repo});

  Future<List<RemoteFile>> listFiles({
    required String repo,
    required String path,
    required String ref,
  });

  Future<String> downloadText({
    required String repo,
    required String path,
    required String ref,
  });
}

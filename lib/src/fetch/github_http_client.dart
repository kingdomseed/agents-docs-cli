import 'dart:convert';
import 'dart:io';

import 'package:agents_docs_cli/src/fetch/github_client.dart';
import 'package:http/http.dart' as http;

class GithubHttpClient implements GithubClient {
  GithubHttpClient({String? authToken, http.Client? httpClient})
    : _authToken = authToken ?? _readEnvToken(),
      _httpClient = httpClient ?? http.Client();

  final String? _authToken;
  final http.Client _httpClient;

  @override
  Future<List<String>> listTagRefs({required String repo}) async {
    final response = await _httpClient.get(
      Uri.https('api.github.com', '/repos/$repo/git/refs/tags'),
      headers: _buildHeaders(),
    );

    if (response.statusCode != 200) {
      throw http.ClientException(
        'GitHub tags API failed: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body) as List<Object?>;
    return decoded
        .whereType<Map<String, Object?>>()
        .map((entry) => entry['ref'] as String)
        .toList();
  }

  @override
  Future<String> downloadText({
    required String repo,
    required String path,
    required String ref,
  }) async {
    final response = await _httpClient.get(
      Uri.https('raw.githubusercontent.com', '/$repo/$ref/$path'),
      headers: _buildHeaders(),
    );

    if (response.statusCode != 200) {
      throw http.ClientException(
        'GitHub raw download failed: ${response.statusCode}',
      );
    }

    return response.body;
  }

  @override
  Future<List<RemoteFile>> listFiles({
    required String repo,
    required String path,
    required String ref,
  }) async {
    final response = await _httpClient.get(
      Uri.https('api.github.com', '/repos/$repo/contents/$path', {'ref': ref}),
      headers: _buildHeaders(),
    );

    if (response.statusCode != 200) {
      throw http.ClientException(
        'GitHub contents API failed: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, Object?> && decoded['type'] == 'file') {
      return [
        RemoteFile(
          path: decoded['path']! as String,
          sha: decoded['sha']! as String,
          size: (decoded['size'] as num?)?.toInt() ?? 0,
        ),
      ];
    }

    if (decoded is List<Object?>) {
      final files = <RemoteFile>[];

      for (final entry in decoded.whereType<Map<String, Object?>>()) {
        final type = entry['type'] as String?;
        final entryPath = entry['path'] as String?;
        if (type == null || entryPath == null) {
          continue;
        }

        if (type == 'file') {
          files.add(
            RemoteFile(
              path: entryPath,
              sha: entry['sha']! as String,
              size: (entry['size'] as num?)?.toInt() ?? 0,
            ),
          );
        } else if (type == 'dir') {
          files.addAll(await listFiles(repo: repo, path: entryPath, ref: ref));
        }
      }

      return files;
    }

    throw const FormatException('Unsupported GitHub contents response');
  }

  Map<String, String> _buildHeaders() {
    final headers = <String, String>{'accept': 'application/vnd.github+json'};

    final authToken = _authToken;
    if (authToken != null && authToken.isNotEmpty) {
      headers['authorization'] = 'Bearer $authToken';
    }

    return headers;
  }

  static String? _readEnvToken() => Platform.environment['GITHUB_TOKEN'];
}

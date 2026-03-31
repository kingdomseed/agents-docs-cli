import 'dart:convert';

import 'package:agents_docs_cli/src/fetch/github_http_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('lists a single file from the GitHub contents API', () async {
    final client = GithubHttpClient(
      authToken: 'token-123',
      httpClient: MockClient((request) async {
        expect(
          request.url.toString(),
          'https://api.github.com/repos/flutter/website/contents/src/content/llms.txt?ref=main',
        );
        expect(request.headers['authorization'], 'Bearer token-123');

        return http.Response(
          jsonEncode({
            'type': 'file',
            'path': 'src/content/llms.txt',
            'sha': 'sha-1',
            'size': 3,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final files = await client.listFiles(
      repo: 'flutter/website',
      path: 'src/content/llms.txt',
      ref: 'main',
    );

    expect(files, hasLength(1));
    expect(files.single.path, 'src/content/llms.txt');
    expect(files.single.sha, 'sha-1');
    expect(files.single.size, 3);
  });

  test('lists tag refs from the GitHub tags API', () async {
    final client = GithubHttpClient(
      authToken: 'token-123',
      httpClient: MockClient((request) async {
        expect(
          request.url.toString(),
          'https://api.github.com/repos/rrousselGit/riverpod/git/refs/tags',
        );
        expect(request.headers['authorization'], 'Bearer token-123');

        return http.Response(
          jsonEncode([
            {'ref': 'refs/tags/riverpod-v3.0.0'},
            {'ref': 'refs/tags/riverpod-v3.0.1'},
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    expect(await client.listTagRefs(repo: 'rrousselGit/riverpod'), [
      'refs/tags/riverpod-v3.0.0',
      'refs/tags/riverpod-v3.0.1',
    ]);
  });

  test('recursively lists files from directory responses', () async {
    final client = GithubHttpClient(
      authToken: 'token-123',
      httpClient: MockClient((request) async {
        final url = request.url.toString();

        if (url ==
            'https://api.github.com/repos/rrousselGit/riverpod/contents/website/docs?ref=riverpod-v3.0.0') {
          return http.Response(
            jsonEncode([
              {
                'type': 'file',
                'path': 'website/docs/index.mdx',
                'sha': 'sha-index',
                'size': 5,
              },
              {'type': 'dir', 'path': 'website/docs/concepts'},
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (url ==
            'https://api.github.com/repos/rrousselGit/riverpod/contents/website/docs/concepts?ref=riverpod-v3.0.0') {
          return http.Response(
            jsonEncode([
              {
                'type': 'file',
                'path': 'website/docs/concepts/providers.mdx',
                'sha': 'sha-providers',
                'size': 7,
              },
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        fail('Unexpected URL: $url');
      }),
    );

    final files = await client.listFiles(
      repo: 'rrousselGit/riverpod',
      path: 'website/docs',
      ref: 'riverpod-v3.0.0',
    );

    expect(files, hasLength(2));
    expect(files.map((file) => file.path), [
      'website/docs/index.mdx',
      'website/docs/concepts/providers.mdx',
    ]);
  });

  test('downloads text from the raw GitHub URL', () async {
    final client = GithubHttpClient(
      authToken: 'token-123',
      httpClient: MockClient((request) async {
        expect(
          request.url.toString(),
          'https://raw.githubusercontent.com/flutter/website/main/src/content/llms.txt',
        );
        expect(request.headers['authorization'], 'Bearer token-123');

        return http.Response('hello docs', 200);
      }),
    );

    final content = await client.downloadText(
      repo: 'flutter/website',
      path: 'src/content/llms.txt',
      ref: 'main',
    );

    expect(content, 'hello docs');
  });
}

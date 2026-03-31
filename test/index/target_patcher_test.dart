import 'package:agents_docs_cli/src/index/target_patcher.dart';
import 'package:test/test.dart';

void main() {
  test('replaces content between docs index sentinels', () {
    const original = '''prefix
<!-- BEGIN_DOCS_INDEX -->
old index
<!-- END_DOCS_INDEX -->
suffix''';

    const replacement = '[flutter]|root:.docs/flutter\n|llms.txt';

    const expected = '''prefix
<!-- BEGIN_DOCS_INDEX -->
[flutter]|root:.docs/flutter
|llms.txt
<!-- END_DOCS_INDEX -->
suffix''';

    expect(
      patchTargetContent(originalContent: original, indexContent: replacement),
      expected,
    );
  });

  test('throws when docs index sentinels are missing', () {
    expect(
      () => patchTargetContent(
        originalContent: 'prefix\nno markers here\nsuffix',
        indexContent: 'new index',
      ),
      throwsFormatException,
    );
  });
}

const _beginSentinel = '<!-- BEGIN_DOCS_INDEX -->';
const _endSentinel = '<!-- END_DOCS_INDEX -->';

String patchTargetContent({
  required String originalContent,
  required String indexContent,
}) {
  final beginIndex = originalContent.indexOf(_beginSentinel);
  final endIndex = originalContent.indexOf(_endSentinel);

  if (beginIndex == -1 || endIndex == -1 || endIndex < beginIndex) {
    throw const FormatException('Docs index sentinels not found');
  }

  final before = originalContent.substring(
    0,
    beginIndex + _beginSentinel.length,
  );
  final after = originalContent.substring(endIndex);

  return '$before\n$indexContent\n$after';
}

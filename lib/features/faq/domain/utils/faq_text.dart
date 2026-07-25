String faqAnswerToPlainText(String value) {
  final withLineBreaks = value.replaceAll(
    RegExp(r'<br\s*/?>|</p>|</li>', caseSensitive: false),
    '\n',
  );
  final withoutTags = withLineBreaks.replaceAll(RegExp(r'<[^>]*>'), '');
  final decoded = _decodeHtmlEntities(withoutTags);

  return decoded
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .join('\n');
}

final RegExp _entityPattern = RegExp(r'&#([xX][0-9a-fA-F]+|[0-9]+);|&amp;');

String _decodeHtmlEntities(String value) {
  final withoutNamedEntities = value
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&nbsp;', ' ');

  return withoutNamedEntities.replaceAllMapped(_entityPattern, (match) {
    final numericBody = match.group(1);
    if (numericBody == null) {
      return '&'; // matched &amp;
    }

    final isHex = numericBody[0] == 'x' || numericBody[0] == 'X';
    final codePoint = int.parse(
      isHex ? numericBody.substring(1) : numericBody,
      radix: isHex ? 16 : 10,
    );
    return String.fromCharCode(codePoint);
  });
}

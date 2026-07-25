/// Converts a FAQ answer's backend-sanitized HTML into plain text, since
/// this app has no rich-text rendering widget.
///
/// `ApplicationInformationHtmlSanitizer` on the backend only ever lets a
/// small whitelist through (`p`, `br`, `strong`, `b`, `em`, `i`, `u`, `ul`,
/// `ol`, `li`, `a`), and HTML-entity-encodes literal `&`/`<`/`>`/`"`/`'`
/// characters in the surrounding text. Block-level boundaries are turned
/// into line breaks first — otherwise a multi-paragraph answer or a bullet
/// list collapses into a single run-on line — then every remaining tag is
/// dropped. Entities are decoded last of all (and `&amp;` decoded last
/// within that), or literal text that already said "&lt;" would be
/// double-decoded into an actual `<`, and "Q&A" would show as "Q&amp;A".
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

String _decodeHtmlEntities(String value) {
  return value
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&');
}

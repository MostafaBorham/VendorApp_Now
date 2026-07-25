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

/// Matches either `&amp;` or any numeric character reference — `&#1610;`
/// (decimal) or `&#x64a;` (hex). The backend entity-encodes *every*
/// non-ASCII character the same way it encodes literal `&`/`<`/`>`/`"`/`'`,
/// so an Arabic answer comes through as a long run of `&#NNNN;` references
/// (each one a single Arabic letter) rather than literal Arabic text — left
/// undecoded, these showed up as raw digit/punctuation runs that then got
/// visually reordered by the RTL bidi algorithm alongside the real Arabic
/// text around them, looking like garbled text rather than a rendering gap.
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

  // Numeric references and &amp; are decoded together, last of all: &#38;/
  // &#x26; mean literal "&", same as &amp; — decoding either any earlier
  // would let it re-form an already-passed entity like "&lt;", which would
  // then never get a second decode pass and stay literal, exactly as
  // `&amp;` decoded last already relied on before numeric entities existed.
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

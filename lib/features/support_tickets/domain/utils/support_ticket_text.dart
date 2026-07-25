/// Parses a backend id/count field that is usually an int but arrives as a
/// string in a few edge cases (e.g. large numbers serialized oddly) —
/// centralised here since the same two-line pattern was previously
/// duplicated across the model, repository and chat provider.
int asInt(Object? value) {
  if (value is int) return value;
  return int.tryParse('$value') ?? 0;
}

/// Cleans up a ticket **description** for plain-text display.
///
/// The backend's `SupportTicketContentSanitizer` runs description text
/// through a `DOMDocument`: it keeps a small whitelist of formatting tags
/// (`<p>`, `<strong>`, `<a>`, ...) and HTML-entity-encodes any literal
/// `&`/`<`/`>`/`"`/`'` characters in the surrounding text so they can't be
/// mistaken for markup. Since this app renders descriptions as plain text
/// (no rich-text widget), the tags are stripped rather than rendered — but
/// the entity encoding must still be *undone*, or a description containing
/// something as ordinary as "Q&A" would literally show "Q&amp;A" to the
/// vendor. Order matters: entities are decoded only *after* stripping tags,
/// and `&amp;` is decoded last of all — otherwise literal text that already
/// said "&lt;" would be double-decoded into an actual `<`.
///
/// Replies are different: the backend stores them as `trim($body)` with no
/// sanitization or entity-encoding at all, so this must never be applied to
/// reply text — doing so would corrupt any literal `<`/`>` a user typed.
String sanitizeDescriptionText(String value) {
  final withoutTags = value.replaceAll(RegExp(r'<[^>]*>'), ' ');
  final decoded = _decodeHtmlEntities(withoutTags);
  return decoded.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _decodeHtmlEntities(String value) {
  return value
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');
}

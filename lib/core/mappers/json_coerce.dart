/// Defensive coercion helpers for parsing loosely-typed JSON payloads.
///
/// Backend fields that are usually an `int`/date/`String` occasionally arrive
/// in another shape (a number serialized as a string, a null, a missing key).
/// These two-line guards were previously copy-pasted across nearly every data
/// mapper — and even re-declared privately inside `core/mappers` itself — so
/// they are centralised here and imported wherever a payload is parsed.
library;

/// Parses a value that should be an `int` but may arrive as a numeric string.
/// Falls back to [fallback] (default `0`) when it is neither.
int coerceInt(Object? raw, {int fallback = 0}) =>
    raw is int ? raw : int.tryParse('$raw') ?? fallback;

/// Parses an ISO-8601 date string into a local [DateTime], or `null` when the
/// value is absent, empty, or unparsable.
DateTime? coerceDateTime(Object? raw) =>
    (raw is! String || raw.isEmpty) ? null : DateTime.tryParse(raw)?.toLocal();

/// Returns [raw] when it is a `String`, otherwise [fallback] (default `''`).
String coerceString(Object? raw, {String fallback = ''}) =>
    raw is String ? raw : fallback;

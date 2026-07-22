import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/legal_document_content.dart';
import '../../data/repositories/legal_content_repository.dart';

/// Fetches the vendor app's Privacy Policy / Terms & Conditions copy once,
/// shared by both [LegalDocumentScreen] instances so navigating from one to
/// the other doesn't re-fetch. A failed fetch surfaces as this provider's
/// `AsyncError` (carrying a `LegalContentException`) rather than a null
/// value, so the screen can classify and message the failure instead of
/// treating every failure the same way.
final legalContentProvider = FutureProvider.autoDispose<LegalDocumentContent>((
  ref,
) async {
  final repository = LegalContentRepository();
  ref.onDispose(repository.dispose);
  return repository.fetch();
});

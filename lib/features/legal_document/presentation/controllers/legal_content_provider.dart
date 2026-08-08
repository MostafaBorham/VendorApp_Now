import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/application/legal_content_providers.dart';

import '../../domain/entities/legal_document_content.dart';

const Duration legalContentCacheTtl = Duration(minutes: 5);

final legalContentProvider = FutureProvider.autoDispose<LegalDocumentContent>((
  ref,
) async {
  final keepAliveLink = ref.keepAlive();
  final expiryTimer = Timer(legalContentCacheTtl, keepAliveLink.close);
  ref.onDispose(expiryTimer.cancel);

  final result = await ref.watch(fetchLegalContentUseCaseProvider).call();
  return result.asFuture();
});

Future<void> refreshLegalContent(WidgetRef ref) async {
  ref.invalidate(legalContentProvider);
  try {
    await ref.read(legalContentProvider.future);
  } catch (_) {
    // Handled by the AsyncValue.error branch in build().
  }
}

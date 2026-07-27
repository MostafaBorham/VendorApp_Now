import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/presentation/messaging/failure_message_resolver.dart';

void main() {
  const messages = FailureMessageSet(
    genericMessage: 'Generic',
    networkMessage: 'Network',
    serverMessage: 'Server',
  );

  test('prefers backend message for non-network failures when available', () {
    final resolved = resolveFailureMessage(
      const ValidationFailure(code: 'validation', message: 'Backend message'),
      messages,
    );

    expect(resolved, 'Backend message');
  });

  test('prefers localized network fallback for network failures', () {
    final resolved = resolveFailureMessage(
      const NetworkFailure(message: 'Transport down'),
      messages,
    );

    expect(resolved, 'Network');
  });

  test('uses server fallback when no backend message is available', () {
    final resolved = resolveFailureMessage(
      const ServerFailure(code: 'server'),
      messages,
    );

    expect(resolved, 'Server');
  });
}

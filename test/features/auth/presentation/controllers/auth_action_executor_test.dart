import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/controllers/auth_action_executor.dart';

void main() {
  group('AuthActionExecutor', () {
    test('returns success data when the action succeeds', () async {
      final outcome = await AuthActionExecutor.execute<String>(
        action: () async => const AppSuccess('token'),
      );

      expect(outcome.isSuccess, isTrue);
      expect(outcome.data, 'token');
      expect(outcome.failure, isNull);
    });

    test(
      'treats a null success payload as failure when data is required',
      () async {
        final outcome = await AuthActionExecutor.execute<String?>(
          action: () async => const AppSuccess<String?>(null),
        );

        expect(outcome.isSuccess, isFalse);
        expect(outcome.failure, isA<UnknownFailure>());
      },
    );

    test('normalizes thrown failures through the provided mapper', () async {
      final outcome = await AuthActionExecutor.execute<String>(
        action: () async => throw StateError('boom'),
        normalizeFailure: (failure) => failure is UnknownFailure
            ? const ServerFailure(code: VendorAuthException.serverCode)
            : failure,
      );

      expect(outcome.isSuccess, isFalse);
      expect(outcome.failure, isA<ServerFailure>());
      expect(outcome.failure?.code, VendorAuthException.serverCode);
    });
  });
}

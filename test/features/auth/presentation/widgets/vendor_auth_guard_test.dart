import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/models/vendor_session.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/widgets/vendor_auth_guard.dart';

class FakeVendorAuthRepository extends VendorAuthRepository {
  FakeVendorAuthRepository({this.restoreSessionHandler});

  final Future<VendorSession?> Function()? restoreSessionHandler;

  @override
  Future<VendorSession?> restoreSession() async {
    final handler = restoreSessionHandler;
    if (handler == null) {
      return null;
    }

    return handler();
  }

  @override
  void dispose() {}
}

void main() {
  testWidgets(
    'VendorAuthGuard redirects suspended sessions to the login route',
    (tester) async {
      final repository = FakeVendorAuthRepository(
        restoreSessionHandler: () async =>
            throw VendorAuthException.suspended(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: VendorAuthGuard(
            authRepository: repository,
            child: const Text('protected page'),
          ),
          routes: {
            AppRoutes.loginScreen: (_) =>
                const Scaffold(body: Text('login page')),
            AppRoutes.createNewPasswordScreen: (_) =>
                const Scaffold(body: Text('change password')),
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('login page'), findsOneWidget);
      expect(find.text('protected page'), findsNothing);
    },
  );
}

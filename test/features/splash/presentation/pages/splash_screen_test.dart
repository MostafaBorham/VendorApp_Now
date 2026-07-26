import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/models/vendor_session.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/splash/presentation/pages/splash_screen.dart';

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
  testWidgets('SplashScreen redirects suspended sessions to the login route', (
    tester,
  ) async {
    final repository = FakeVendorAuthRepository(
      restoreSessionHandler: () async => throw VendorAuthException.suspended(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          authRepository: repository,
          bootstrapDelay: Duration.zero,
          logoOverride: const SizedBox.shrink(),
        ),
        routes: {
          AppRoutes.loginScreen: (_) =>
              const Scaffold(body: Text('login page')),
          AppRoutes.main: (_) => const Scaffold(body: Text('main page')),
          AppRoutes.createNewPasswordScreen: (_) =>
              const Scaffold(body: Text('change password')),
        },
      ),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('login page'), findsOneWidget);
    expect(find.text('main page'), findsNothing);
  });

  testWidgets(
    'SplashScreen keeps the cached session on a network failure instead of '
    'forcing a fresh login',
    (tester) async {
      final repository = FakeVendorAuthRepository(
        restoreSessionHandler: () async => throw VendorAuthException.network(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            authRepository: repository,
            bootstrapDelay: Duration.zero,
            logoOverride: const SizedBox.shrink(),
          ),
          routes: {
            AppRoutes.loginScreen: (_) =>
                const Scaffold(body: Text('login page')),
            AppRoutes.main: (_) => const Scaffold(body: Text('main page')),
            AppRoutes.createNewPasswordScreen: (_) =>
                const Scaffold(body: Text('change password')),
          },
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('main page'), findsOneWidget);
      expect(find.text('login page'), findsNothing);
    },
  );

  testWidgets(
    'SplashScreen keeps the cached session on an unexpected server error',
    (tester) async {
      final repository = FakeVendorAuthRepository(
        restoreSessionHandler: () async => throw VendorAuthException.server(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            authRepository: repository,
            bootstrapDelay: Duration.zero,
            logoOverride: const SizedBox.shrink(),
          ),
          routes: {
            AppRoutes.loginScreen: (_) =>
                const Scaffold(body: Text('login page')),
            AppRoutes.main: (_) => const Scaffold(body: Text('main page')),
            AppRoutes.createNewPasswordScreen: (_) =>
                const Scaffold(body: Text('change password')),
          },
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('main page'), findsOneWidget);
      expect(find.text('login page'), findsNothing);
    },
  );

  testWidgets(
    'SplashScreen still logs out when restoreSession finds no cached token',
    (tester) async {
      final repository = FakeVendorAuthRepository(
        restoreSessionHandler: () async => null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            authRepository: repository,
            bootstrapDelay: Duration.zero,
            logoOverride: const SizedBox.shrink(),
          ),
          routes: {
            AppRoutes.loginScreen: (_) =>
                const Scaffold(body: Text('login page')),
            AppRoutes.main: (_) => const Scaffold(body: Text('main page')),
            AppRoutes.createNewPasswordScreen: (_) =>
                const Scaffold(body: Text('change password')),
          },
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('login page'), findsOneWidget);
      expect(find.text('main page'), findsNothing);
    },
  );
}

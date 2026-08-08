import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/controllers/login_controller.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/screens/login_screen.dart';

class FakeVendorAuthRepository extends VendorAuthRepositoryImpl {
  FakeVendorAuthRepository({this.loginHandler});

  final Future<VendorSession> Function({
    required String email,
    required String password,
  })?
  loginHandler;

  @override
  Future<VendorSession> login({
    required String email,
    required String password,
    bool remember = false,
  }) async {
    final handler = loginHandler;
    if (handler != null) {
      return handler(email: email, password: password);
    }

    return VendorSession(
      token: 'token',
      actorType: 'vendor',
      vendorId: 1,
      email: email,
      mustChangePassword: false,
    );
  }

  @override
  void dispose() {}
}

Widget buildTestableLoginScreen(LoginController controller) {
  // ProviderScope is required because the screen resolves its AuthFlowCoordinator
  // from `authFlowCoordinatorProvider`; the controller stays injected directly.
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: LoginScreen(loginController: controller),
    ),
  );
}

void main() {
  testWidgets(
    'LoginScreen hides required errors until the user interacts or submits',
    (tester) async {
      final controller = LoginController(
        repository: FakeVendorAuthRepository(),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(buildTestableLoginScreen(controller));
      await tester.pumpAndSettle();

      expect(find.text('Email is required'), findsNothing);
      expect(find.text('Password is required'), findsNothing);

      ElevatedButton loginButton() =>
          tester.widget<ElevatedButton>(find.byType(ElevatedButton));

      expect(loginButton().onPressed, isNull);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'vendor@example.com',
      );
      await tester.pump();

      expect(find.text('Email is required'), findsNothing);
      expect(find.text('Password is required'), findsNothing);
      expect(loginButton().onPressed, isNull);

      await tester.enterText(find.byType(TextFormField).at(1), 'Secret123');
      await tester.pump();

      expect(find.text('Email is required'), findsNothing);
      expect(find.text('Password is required'), findsNothing);
      expect(loginButton().onPressed, isNotNull);
    },
  );
}

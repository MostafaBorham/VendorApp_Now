import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/controllers/login_controller.dart';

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
  }) {
    final handler = loginHandler;
    if (handler != null) {
      return handler(email: email, password: password);
    }

    return Future.value(
      VendorSession(
        token: 'token',
        actorType: 'vendor',
        vendorId: 1,
        email: email,
        mustChangePassword: false,
      ),
    );
  }

  @override
  void dispose() {}
}

void main() {
  group('LoginController', () {
    test(
      'login toggles isSubmitting and returns the session on success',
      () async {
        final controller = LoginController(
          repository: FakeVendorAuthRepository(),
        );
        addTearDown(controller.dispose);

        expect(controller.isSubmitting, isFalse);

        final future = controller.login(
          email: 'owner@vendor.test',
          password: 'password',
        );

        expect(controller.isSubmitting, isTrue);

        final session = await future;

        expect(controller.isSubmitting, isFalse);
        expect(controller.error, isNull);
        expect(session?.vendorId, 1);
      },
    );

    test('login stores the exact VendorAuthException on failure', () async {
      final controller = LoginController(
        repository: FakeVendorAuthRepository(
          loginHandler: ({required email, required password}) =>
              Future.error(VendorAuthException.invalidCredentials('nope')),
        ),
      );
      addTearDown(controller.dispose);

      final session = await controller.login(
        email: 'owner@vendor.test',
        password: 'wrong',
      );

      expect(session, isNull);
      expect(controller.isSubmitting, isFalse);
      expect(
        controller.error?.code,
        VendorAuthException.invalidCredentialsCode,
      );
    });

    test(
      'login wraps an unexpected non-VendorAuthException as a server error',
      () async {
        final controller = LoginController(
          repository: FakeVendorAuthRepository(
            loginHandler: ({required email, required password}) =>
                Future.error(StateError('boom')),
          ),
        );
        addTearDown(controller.dispose);

        final session = await controller.login(
          email: 'owner@vendor.test',
          password: 'password',
        );

        expect(session, isNull);
        expect(controller.error?.code, VendorAuthException.serverCode);
      },
    );

    test(
      'login ignores a second call while one is already in flight',
      () async {
        var callCount = 0;
        final controller = LoginController(
          repository: FakeVendorAuthRepository(
            loginHandler: ({required email, required password}) async {
              callCount++;
              await Future<void>.delayed(const Duration(milliseconds: 20));
              return VendorSession(
                token: 'token',
                actorType: 'vendor',
                vendorId: 1,
                email: email,
                mustChangePassword: false,
              );
            },
          ),
        );
        addTearDown(controller.dispose);

        final first = controller.login(email: 'a@b.com', password: 'password');
        final second = controller.login(email: 'a@b.com', password: 'password');

        expect(await second, isNull);
        expect(await first, isNotNull);
        expect(callCount, 1);
      },
    );

    test('clearError resets the error field', () async {
      final controller = LoginController(
        repository: FakeVendorAuthRepository(
          loginHandler: ({required email, required password}) =>
              Future.error(VendorAuthException.invalidCredentials()),
        ),
      );
      addTearDown(controller.dispose);

      await controller.login(email: 'a@b.com', password: 'wrong');
      expect(controller.error, isNotNull);

      controller.clearError();

      expect(controller.error, isNull);
    });
  });
}

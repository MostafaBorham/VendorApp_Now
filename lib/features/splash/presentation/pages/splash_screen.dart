import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:svg_flutter/svg.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    VendorAuthRepository? authRepository,
    this.bootstrapDelay = const Duration(seconds: 2),
    this.logoOverride,
  }) : _authRepository = authRepository;

  final VendorAuthRepository? _authRepository;
  final Duration bootstrapDelay;
  final Widget? logoOverride;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final VendorAuthRepository _authRepository =
      widget._authRepository ?? VendorAuthRepository();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrap();
    });
  }

  Future<void> _bootstrap() async {
    await Future<void>.delayed(widget.bootstrapDelay);

    if (!mounted) {
      return;
    }

    late final String nextRoute;

    try {
      final session = await _authRepository.restoreSession();
      nextRoute = session == null
          ? AppRoutes.loginScreen
          : session.mustChangePassword
          ? AppRoutes.createNewPasswordScreen
          : AppRoutes.main;
    } on VendorAuthException {
      nextRoute = AppRoutes.loginScreen;
    } catch (_) {
      nextRoute = AppRoutes.loginScreen;
    }

    if (!mounted) {
      return;
    }

    Navigator.pushNamedAndRemoveUntil(context, nextRoute, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child:
            widget.logoOverride ?? SvgPicture.asset(AppSvgIcons.splashLogoIcon),
      ),
    );
  }

  @override
  void dispose() {
    _authRepository.dispose();
    super.dispose();
  }
}

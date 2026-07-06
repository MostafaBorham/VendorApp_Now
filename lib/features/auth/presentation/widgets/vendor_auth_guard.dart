import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';

class VendorAuthGuard extends StatefulWidget {
  const VendorAuthGuard({
    super.key,
    required this.child,
    VendorAuthRepository? authRepository,
  }) : _authRepository = authRepository;

  final Widget child;
  final VendorAuthRepository? _authRepository;

  @override
  State<VendorAuthGuard> createState() => _VendorAuthGuardState();
}

class _VendorAuthGuardState extends State<VendorAuthGuard> {
  late final VendorAuthRepository _authRepository =
      widget._authRepository ?? VendorAuthRepository();
  bool _ready = false;
  bool _allowed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _guard();
    });
  }

  Future<void> _guard() async {
    try {
      final session = await _authRepository.restoreSession();

      if (!mounted) {
        return;
      }

      if (session == null) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.loginScreen, (route) => false);
        return;
      }

      if (session.mustChangePassword) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.createNewPasswordScreen,
          (route) => false,
        );
        return;
      }

      setState(() {
        _allowed = true;
        _ready = true;
      });
    } on VendorAuthException {
      if (!mounted) {
        return;
      }

      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.loginScreen, (route) => false);
    } catch (_) {
      if (!mounted) {
        return;
      }

      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.loginScreen, (route) => false);
    }
  }

  @override
  void dispose() {
    _authRepository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_allowed) {
      return const SizedBox.shrink();
    }

    return widget.child;
  }
}

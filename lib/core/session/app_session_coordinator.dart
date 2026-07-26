// ignore_for_file: prefer_initializing_formals

import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/route/app_navigation.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';

import 'session_cleanup_service.dart';

class AppSessionCoordinator {
  AppSessionCoordinator({required SessionCleanupService cleanupService})
    : _cleanupService = cleanupService;

  final SessionCleanupService _cleanupService;

  bool _isHandlingExpiry = false;

  Future<void> handleSessionExpired() async {
    if (_isHandlingExpiry) return;

    _isHandlingExpiry = true;
    try {
      await _cleanupService.clear();
    } finally {
      rootNavigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.loginScreen,
        (route) => false,
      );
      _isHandlingExpiry = false;
    }
  }

  Future<void> completeLocalLogout() async {
    await _cleanupService.clear();
  }

  void showLogoutFailure(String message) {
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';

import '../../domain/models/vendor_complaint.dart';
import '../pages/submission_details_screen.dart';

class SubmissionsFlowCoordinator {
  const SubmissionsFlowCoordinator({required this.navigator});

  final AppNavigator navigator;

  Future<void> openSubmissionDetails(
    BuildContext context, {
    required VendorComplaint submission,
  }) async {
    await navigator.pushPage(
      context,
      (_) => SubmissionDetailsScreen(submission: submission),
    );
  }
}

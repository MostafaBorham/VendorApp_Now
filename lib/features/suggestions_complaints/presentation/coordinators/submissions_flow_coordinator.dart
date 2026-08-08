import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';

import '../../domain/entities/vendor_complaint.dart';
import '../screens/submission_details_screen.dart';

class SubmissionsFlowCoordinator {
  const SubmissionsFlowCoordinator({required this.navigator});

  final AppNavigator navigator;

  /// Opens the submission form. Completes once the vendor comes back, so the
  /// caller can refresh a list that may now have a new entry.
  Future<void> openNewSubmission(BuildContext context) {
    return navigator.pushNamed<void>(context, AppRoutes.suggestionsScreen);
  }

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

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/constants/complaint_status.dart';
import '../../domain/constants/complaint_submission_type.dart';
import '../../domain/entities/vendor_complaint.dart';
import 'submission_card.dart';
import 'submission_stats_row.dart';

/// The counters and cards, skeletonized, while the first page is in flight.
class SubmissionsSkeleton extends StatelessWidget {
  const SubmissionsSkeleton({super.key});

  static const int _itemCount = 4;

  static final List<VendorComplaint> _placeholders = [
    VendorComplaint(
      id: 0,
      reference: 'CMP-00000',
      type: ComplaintSubmissionType.suggestion,
      message: 'Sample submission message for the loading skeleton.',
      status: ComplaintStatus.newSubmission,
      adminNote: null,
      createdAt: null,
    ),
    VendorComplaint(
      id: 1,
      reference: 'CMP-00000',
      type: ComplaintSubmissionType.complaint,
      message: 'Shorter sample message.',
      status: ComplaintStatus.resolved,
      adminNote: null,
      createdAt: null,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: SubmissionStatsRow(submissions: _placeholders),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              itemCount: _itemCount,
              separatorBuilder: (_, _) => const Gap(16),
              itemBuilder: (context, index) => SubmissionCard(
                submission: _placeholders[index % _placeholders.length],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

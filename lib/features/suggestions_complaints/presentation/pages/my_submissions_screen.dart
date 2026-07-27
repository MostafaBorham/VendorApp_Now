import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/pagination_scroll_controller.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/action_toast.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/application/complaints_providers.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/contracts/vendor_complaints_repository.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/usecases/complaints_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/coordinators/submissions_flow_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/viewmodels/my_submissions_controller.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/constants/complaint_status.dart';
import '../../domain/constants/complaint_submission_type.dart';
import '../../domain/models/vendor_complaint.dart';
import '../widgets/submission_card.dart';

class MySubmissionsScreen extends ConsumerStatefulWidget {
  const MySubmissionsScreen({super.key, this.repository});

  final VendorComplaintsRepositoryContract? repository;

  @override
  ConsumerState<MySubmissionsScreen> createState() =>
      _MySubmissionsScreenState();
}

class _MySubmissionsScreenState extends ConsumerState<MySubmissionsScreen> {
  static const double _loadMoreThreshold = 300;
  static const SubmissionsFlowCoordinator _flowCoordinator =
      SubmissionsFlowCoordinator(navigator: AppNavigator());

  late final PaginationScrollController _paginationController;
  late MySubmissionsController _controller;

  FetchVendorComplaintsPageUseCase get _fetchComplaintsPageUseCase {
    final repository = widget.repository;
    if (repository != null) {
      return FetchVendorComplaintsPageUseCase(repository);
    }
    return ref.read(fetchVendorComplaintsPageUseCaseProvider);
  }

  @override
  void initState() {
    super.initState();
    _controller = _createController();
    _paginationController = PaginationScrollController(
      loadMoreThreshold: _loadMoreThreshold,
      onLoadMore: _controller.loadMore,
    );
    _controller.initialize();
  }

  @override
  void didUpdateWidget(covariant MySubmissionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository == widget.repository) {
      return;
    }

    _controller.dispose();
    _controller = _createController();
    _controller.updateMessages(
      loadMoreFailedMessage: context.translate.submissionsLoadMoreFailedMessage,
    );
    _controller.initialize();
  }

  MySubmissionsController _createController() {
    return MySubmissionsController(
      fetchComplaintsPage: _fetchComplaintsPageUseCase,
      loadMoreFailedMessage: '',
      onMessage: _showMessage,
    );
  }

  @override
  void dispose() {
    _paginationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ActionToast.show(context, message);
  }

  void _openDetails(VendorComplaint submission) {
    _flowCoordinator.openSubmissionDetails(context, submission: submission);
  }

  @override
  Widget build(BuildContext context) {
    _controller.updateMessages(
      loadMoreFailedMessage: context.translate.submissionsLoadMoreFailedMessage,
    );
    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.mySubmissionsTitle,
      ),
      backgroundColor: AppColors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final state = _controller.state;
    if (state.isLoading) {
      return const _SubmissionsSkeleton();
    }

    if (state.hasError) {
      return _SubmissionsErrorState(
        isNetworkError: state.isNetworkError,
        onRetry: _controller.loadSubmissions,
      );
    }

    if (state.items.isEmpty) {
      return Center(
        child: CommonText(
          context.translate.submissionsEmpty,
          fontSize: 16,
          weight: FontWeight.w500,
          color: AppColors.neutral500,
          alignment: TextAlign.center,
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary500Main,
      onRefresh: _controller.loadSubmissions,
      child: ListView.separated(
        controller: _paginationController.scrollController,
        padding: const EdgeInsets.all(18),
        itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const Gap(12),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            );
          }

          final submission = state.items[index];
          return SubmissionCard(
            key: ValueKey(submission.id),
            submission: submission,
            onTap: () => _openDetails(submission),
          );
        },
      ),
    );
  }
}

class _SubmissionsErrorState extends StatelessWidget {
  const _SubmissionsErrorState({
    required this.isNetworkError,
    required this.onRetry,
  });

  final bool isNetworkError;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CommonText(
              context.translate.submissionsLoadErrorTitle,
              fontSize: 20,
              weight: FontWeight.w600,
              color: AppColors.neutral1200,
            ),
            const Gap(8),
            CommonText(
              isNetworkError
                  ? context.translate.suggestionsSubmitFailedNetwork
                  : context.translate.submissionsLoadErrorMessage,
              fontSize: 15,
              weight: FontWeight.w500,
              color: AppColors.neutral600,
              alignment: TextAlign.center,
            ),
            const Gap(12),
            TextButton(
              onPressed: onRetry,
              child: CommonText(
                context.translate.retryButtonLabel,
                fontSize: 16,
                weight: FontWeight.w600,
                color: AppColors.primary500Main,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmissionsSkeleton extends StatelessWidget {
  const _SubmissionsSkeleton();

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
      child: ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: _itemCount,
        separatorBuilder: (_, _) => const Gap(12),
        itemBuilder: (context, index) => SubmissionCard(
          submission: _placeholders[index % _placeholders.length],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/pagination_scroll_controller.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/application/complaints_providers.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/contracts/vendor_complaints_repository.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/usecases/complaints_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/coordinators/submissions_flow_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/coordinators/submissions_flow_providers.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/controllers/complaint_submission_controller.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/controllers/my_submissions_controller.dart';

import '../../domain/models/vendor_complaint.dart';
import '../widgets/submission_card.dart';
import '../widgets/submission_stats_row.dart';
import '../widgets/submissions_error_state.dart';
import '../widgets/submissions_skeleton.dart';

class MySubmissionsScreen extends ConsumerStatefulWidget {
  const MySubmissionsScreen({super.key, this.repository});

  final VendorComplaintsRepositoryContract? repository;

  @override
  ConsumerState<MySubmissionsScreen> createState() =>
      _MySubmissionsScreenState();
}

class _MySubmissionsScreenState extends ConsumerState<MySubmissionsScreen> {
  static const double _loadMoreThreshold = 300;
  late final SubmissionsFlowCoordinator _flowCoordinator = ref.read(
    submissionsFlowCoordinatorProvider,
  );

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
    AppToast.showError(context, message);
  }

  void _openDetails(VendorComplaint submission) {
    _flowCoordinator.openSubmissionDetails(context, submission: submission);
  }

  @override
  Widget build(BuildContext context) {
    _controller.updateMessages(
      loadMoreFailedMessage: context.translate.submissionsLoadMoreFailedMessage,
    );
    // Coming back from the form doesn't mean anything was sent — a completed
    // submit does, and it's the only thing that leaves this list stale.
    ref.listen(complaintSubmissionProvider, (previous, next) {
      final submitted =
          previous?.isLoading == true && !next.isLoading && !next.hasError;
      if (submitted) {
        _controller.loadSubmissions();
      }
    });
    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.suggestionsTitle,
      ),
      backgroundColor: AppColors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => _buildBody(),
      ),
      persistentFooterButtons: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: PrimaryActionButton(
            label: context.translate.submissionsSubmitNewCta,
            isEnabled: true,
            height: 50,
            borderRadius: 8,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            onPressed: () => _flowCoordinator.openNewSubmission(context),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    final state = _controller.state;
    if (state.isLoading) {
      return const SubmissionsSkeleton();
    }

    if (state.hasError) {
      return SubmissionsErrorState(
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

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          child: SubmissionStatsRow(submissions: state.items),
        ),
        Expanded(child: _buildList(state.items, state.isLoadingMore)),
      ],
    );
  }

  Widget _buildList(List<VendorComplaint> submissions, bool isLoadingMore) {
    return RefreshIndicator(
      color: AppColors.primary500Main,
      onRefresh: _controller.loadSubmissions,
      child: ListView.separated(
        controller: _paginationController.scrollController,
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        itemCount: submissions.length + (isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const Gap(16),
        itemBuilder: (context, index) {
          if (index >= submissions.length) {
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

          final submission = submissions[index];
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

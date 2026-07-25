import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../data/models/vendor_complaint.dart';
import '../../data/repositories/vendor_complaints_repository.dart';
import '../../domain/constants/complaint_status.dart';
import '../../domain/constants/complaint_submission_type.dart';
import '../../domain/exceptions/vendor_complaints_exception.dart';
import '../widgets/submission_card.dart';
import 'submission_details_screen.dart';

/// Screen: the vendor's own suggestion/complaint history — every submission
/// they've made, its current status, and support's reply once there is one.
///
/// Pages on demand as the vendor scrolls (this history only ever grows, so
/// it is never eagerly aggregated up front) — mirrors the "Orders Log"
/// tab's identical reasoning and implementation.
class MySubmissionsScreen extends StatefulWidget {
  const MySubmissionsScreen({super.key, this.repository});

  /// Test-only injection seam.
  final VendorComplaintsRepository? repository;

  @override
  State<MySubmissionsScreen> createState() => _MySubmissionsScreenState();
}

class _MySubmissionsScreenState extends State<MySubmissionsScreen> {
  late final VendorComplaintsRepository _repository =
      widget.repository ?? VendorComplaintsRepository();

  /// How close to the bottom (in pixels) the vendor must scroll before the
  /// next page is requested.
  static const double _loadMoreThreshold = 300;

  final ScrollController _scrollController = ScrollController();

  List<VendorComplaint> _submissions = [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  bool _isNetworkError = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadSubmissions();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    if (widget.repository == null) {
      _repository.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      _loadMore();
    }
  }

  /// Resets to the first page — the initial load, a pull-to-refresh, or the
  /// error state's retry.
  Future<void> _loadSubmissions() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final result = await _repository.fetchMySubmissionsPage(page: 1);

      if (!mounted) return;
      setState(() {
        _submissions = result.submissions;
        _currentPage = 1;
        _hasMore = result.hasMore;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isNetworkError = e is VendorComplaintsException && e.isNetworkFailure;
        _isLoading = false;
      });
    }
  }

  /// Fetches the next page and appends it — triggered by [_onScroll] nearing
  /// the end of the list.
  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || _hasError || !_hasMore) return;

    setState(() => _isLoadingMore = true);

    final nextPage = _currentPage + 1;
    try {
      final result = await _repository.fetchMySubmissionsPage(page: nextPage);

      if (!mounted) return;
      setState(() {
        _submissions.addAll(result.submissions);
        _currentPage = nextPage;
        _hasMore = result.hasMore;
        _isLoadingMore = false;
      });
    } catch (_) {
      // Quiet failure — the next scroll-triggered attempt (or a manual
      // pull-to-refresh) retries; a background continuation of an
      // already-successful load shouldn't disrupt what's already showing.
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  void _openDetails(VendorComplaint submission) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SubmissionDetailsScreen(submission: submission)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBarWithBackButton(title: context.translate.mySubmissionsTitle),
      backgroundColor: AppColors.white,
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const _SubmissionsSkeleton();
    }

    if (_hasError) {
      return _SubmissionsErrorState(
        isNetworkError: _isNetworkError,
        onRetry: _loadSubmissions,
      );
    }

    if (_submissions.isEmpty) {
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
      onRefresh: _loadSubmissions,
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.all(18),
        itemCount: _submissions.length + (_isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const Gap(12),
        itemBuilder: (context, index) {
          if (index >= _submissions.length) {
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

          final submission = _submissions[index];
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

/// Shared centred title/message/retry layout for the load-error state —
/// distinguishes a network failure from a generic one, same reasoning as
/// `OrderLoadErrorState`/`_LegalMessageState` elsewhere in the app.
class _SubmissionsErrorState extends StatelessWidget {
  const _SubmissionsErrorState({required this.isNetworkError, required this.onRetry});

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

/// Shown while the submission history's first fetch is in flight — the real
/// [SubmissionCard] filled with placeholder content and shaded by
/// [Skeletonizer], so the loading screen already previews the shape of
/// what's coming.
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
        itemBuilder: (context, index) =>
            SubmissionCard(submission: _placeholders[index % _placeholders.length]),
      ),
    );
  }
}

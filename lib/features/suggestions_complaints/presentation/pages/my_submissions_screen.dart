import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/application/complaints_providers.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/application/complaints_queries.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/contracts/vendor_complaints_repository.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/usecases/complaints_use_cases.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/constants/complaint_status.dart';
import '../../domain/constants/complaint_submission_type.dart';
import '../../domain/exceptions/vendor_complaints_exception.dart';
import '../../domain/models/vendor_complaint.dart';
import '../widgets/submission_card.dart';
import 'submission_details_screen.dart';

class MySubmissionsScreen extends ConsumerStatefulWidget {
  const MySubmissionsScreen({super.key, this.repository});

  final VendorComplaintsRepositoryContract? repository;

  @override
  ConsumerState<MySubmissionsScreen> createState() =>
      _MySubmissionsScreenState();
}

class _MySubmissionsScreenState extends ConsumerState<MySubmissionsScreen> {
  static const double _loadMoreThreshold = 300;

  final ScrollController _scrollController = ScrollController();

  List<VendorComplaint> _submissions = [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  bool _isNetworkError = false;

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
    _scrollController.addListener(_onScroll);
    _loadSubmissions();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      _loadMore();
    }
  }

  Future<void> _loadSubmissions() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final result = await _fetchComplaintsPageUseCase(
        const FetchVendorComplaintsPageQuery(page: 1),
      );
      final page = result.dataOrNull;
      final failure = result.failureOrNull;
      if (page == null) {
        if (!mounted) return;
        setState(() {
          _hasError = true;
          _isNetworkError = failure?.isNetworkFailure ?? false;
          _isLoading = false;
        });
        return;
      }

      if (!mounted) return;
      setState(() {
        _submissions = page.submissions;
        _currentPage = 1;
        _hasMore = page.hasMore;
        _isLoading = false;
      });
    } on VendorComplaintsException catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isNetworkError = e.isNetworkFailure;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || _hasError || !_hasMore) return;

    setState(() => _isLoadingMore = true);

    final nextPage = _currentPage + 1;
    try {
      final result = await _fetchComplaintsPageUseCase(
        FetchVendorComplaintsPageQuery(page: nextPage),
      );
      final page = result.dataOrNull;
      if (page == null) {
        if (!mounted) return;
        setState(() => _isLoadingMore = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(context.translate.submissionsLoadMoreFailedMessage),
            ),
          );
        return;
      }

      if (!mounted) return;
      setState(() {
        _submissions.addAll(page.submissions);
        _currentPage = nextPage;
        _hasMore = page.hasMore;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(context.translate.submissionsLoadMoreFailedMessage),
          ),
        );
    }
  }

  void _openDetails(VendorComplaint submission) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubmissionDetailsScreen(submission: submission),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.mySubmissionsTitle,
      ),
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

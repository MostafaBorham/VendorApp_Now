import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/application/complaints_queries.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/exceptions/vendor_complaints_exception.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/models/vendor_complaints_page.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/usecases/complaints_use_cases.dart';

import 'my_submissions_state.dart';

class MySubmissionsController extends ChangeNotifier {
  MySubmissionsController({
    required this._fetchComplaintsPage,
    required this._loadMoreFailedMessage,
    required this._onMessage,
  });

  final FetchVendorComplaintsPageUseCase _fetchComplaintsPage;
  final ValueChanged<String> _onMessage;

  MySubmissionsState _state = MySubmissionsState.initial();
  MySubmissionsState get state => _state;

  int _generation = 0;
  bool _isDisposed = false;
  String _loadMoreFailedMessage;

  void updateMessages({required String loadMoreFailedMessage}) {
    _loadMoreFailedMessage = loadMoreFailedMessage;
  }

  Future<void> initialize() {
    return loadSubmissions();
  }

  Future<void> loadSubmissions() async {
    final generation = ++_generation;
    _emit(
      _state.copyWith(isLoading: true, hasError: false, isNetworkError: false),
    );

    try {
      final result = await _fetchComplaintsPage(
        const FetchVendorComplaintsPageQuery(page: 1),
      );
      if (_shouldIgnore(generation)) {
        return;
      }

      final page = result.dataOrNull;
      final failure = result.failureOrNull;
      if (page == null) {
        _emit(
          _state.copyWith(
            isLoading: false,
            hasError: true,
            isNetworkError: failure?.isNetworkFailure ?? false,
          ),
        );
        return;
      }

      _replacePage(page, currentPage: 1, isLoading: false);
    } catch (error) {
      if (_shouldIgnore(generation)) {
        return;
      }

      _emit(
        _state.copyWith(
          isLoading: false,
          hasError: true,
          isNetworkError: _isNetworkFailure(error),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (_state.isLoading ||
        _state.isLoadingMore ||
        _state.hasError ||
        !_state.hasMore) {
      return;
    }

    final generation = ++_generation;
    final nextPage = _state.currentPage + 1;
    _emit(_state.copyWith(isLoadingMore: true));

    try {
      final result = await _fetchComplaintsPage(
        FetchVendorComplaintsPageQuery(page: nextPage),
      );
      if (_shouldIgnore(generation)) {
        return;
      }

      final page = result.dataOrNull;
      if (page == null) {
        _emit(_state.copyWith(isLoadingMore: false));
        _onMessage(_loadMoreFailedMessage);
        return;
      }

      _replacePage(
        VendorComplaintsPage(
          submissions: [..._state.submissions, ...page.submissions],
          hasMore: page.hasMore,
        ),
        currentPage: nextPage,
        isLoadingMore: false,
      );
    } catch (_) {
      if (_shouldIgnore(generation)) {
        return;
      }

      _emit(_state.copyWith(isLoadingMore: false));
      _onMessage(_loadMoreFailedMessage);
    }
  }

  bool _isNetworkFailure(Object error) {
    return (error is VendorComplaintsException && error.isNetworkFailure) ||
        (error is AppFailure && error.isNetworkFailure);
  }

  void _replacePage(
    VendorComplaintsPage page, {
    required int currentPage,
    bool isLoading = false,
    bool isLoadingMore = false,
  }) {
    _emit(
      _state.copyWith(
        submissions: List.unmodifiable(page.submissions),
        currentPage: currentPage,
        hasMore: page.hasMore,
        isLoading: isLoading,
        isLoadingMore: isLoadingMore,
        hasError: false,
        isNetworkError: false,
      ),
    );
  }

  void _emit(MySubmissionsState nextState) {
    if (_isDisposed) {
      return;
    }

    _state = nextState;
    notifyListeners();
  }

  bool _shouldIgnore(int generation) {
    return _isDisposed || generation != _generation;
  }

  @override
  void dispose() {
    if (_isDisposed) {
      return;
    }

    _isDisposed = true;
    _generation++;
    super.dispose();
  }
}

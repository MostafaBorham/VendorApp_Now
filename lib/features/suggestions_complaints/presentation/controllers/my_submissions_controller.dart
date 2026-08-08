import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/paginated_list_controller.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/usecases/complaints_queries.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/exceptions/vendor_complaints_exception.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/entities/vendor_complaint.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/usecases/complaints_use_cases.dart';

class MySubmissionsController extends PaginatedListController<VendorComplaint> {
  MySubmissionsController({
    required this.fetchComplaintsPage,
    required this.loadMoreFailedMessage,
    required this.onMessage,
  });

  final FetchVendorComplaintsPageUseCase fetchComplaintsPage;
  final ValueChanged<String> onMessage;
  String loadMoreFailedMessage;

  void updateMessages({required String loadMoreFailedMessage}) {
    this.loadMoreFailedMessage = loadMoreFailedMessage;
  }

  Future<void> loadSubmissions() async {
    await loadFirstPage();
  }

  @override
  Future<AppResult<PaginatedItemsPage<VendorComplaint>>> fetchPage(
    int page,
  ) async {
    final result = await fetchComplaintsPage(
      FetchVendorComplaintsPageQuery(page: page),
    );
    return result.when(
      success: (value) => AppSuccess(
        PaginatedItemsPage<VendorComplaint>(
          items: value.submissions,
          hasMore: value.hasMore,
        ),
      ),
      failure: AppFailureResult.new,
    );
  }

  @override
  bool isNetworkFailure(Object error) {
    return (error is VendorComplaintsException && error.isNetworkFailure) ||
        (error is AppFailure && error.isNetworkFailure);
  }

  @override
  void onLoadMoreFailed() {
    onMessage(loadMoreFailedMessage);
  }
}

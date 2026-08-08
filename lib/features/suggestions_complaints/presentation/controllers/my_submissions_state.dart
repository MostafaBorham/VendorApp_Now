import '../../domain/entities/vendor_complaint.dart';

class MySubmissionsState {
  const MySubmissionsState({
    required this.submissions,
    this.currentPage = 1,
    this.hasMore = false,
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasError = false,
    this.isNetworkError = false,
  });

  factory MySubmissionsState.initial() =>
      const MySubmissionsState(submissions: []);

  final List<VendorComplaint> submissions;
  final int currentPage;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasError;
  final bool isNetworkError;

  MySubmissionsState copyWith({
    List<VendorComplaint>? submissions,
    int? currentPage,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasError,
    bool? isNetworkError,
  }) {
    return MySubmissionsState(
      submissions: submissions ?? this.submissions,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasError: hasError ?? this.hasError,
      isNetworkError: isNetworkError ?? this.isNetworkError,
    );
  }
}

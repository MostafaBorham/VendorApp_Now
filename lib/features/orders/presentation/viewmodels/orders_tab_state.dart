import '../widgets/order_model.dart';

class OrdersTabState {
  const OrdersTabState({
    required this.orders,
    this.isLoading = true,
    this.hasError = false,
    this.isNetworkError = false,
    this.processingOrderUuids = const <String>{},
  });

  factory OrdersTabState.initial() => const OrdersTabState(orders: []);

  final List<OrderModel> orders;
  final bool isLoading;
  final bool hasError;
  final bool isNetworkError;
  final Set<String> processingOrderUuids;

  OrdersTabState copyWith({
    List<OrderModel>? orders,
    bool? isLoading,
    bool? hasError,
    bool? isNetworkError,
    Set<String>? processingOrderUuids,
  }) {
    return OrdersTabState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      isNetworkError: isNetworkError ?? this.isNetworkError,
      processingOrderUuids: processingOrderUuids ?? this.processingOrderUuids,
    );
  }
}

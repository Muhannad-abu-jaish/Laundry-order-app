import '../../data/models/order_model.dart';

abstract class OrderState {}


class OrderInitial extends OrderState {}


class OrderLoading extends OrderState {}


class DashboardStatsLoaded extends OrderState {
  final int totalOrders;
  final double totalRevenue;

  DashboardStatsLoaded({
    required this.totalOrders,
    required this.totalRevenue,
  });
}

class OrdersLoaded extends OrderState {
  final List<OrderModel> orders;
  final Map<String, int> statusCounts;
  OrdersLoaded(this.orders, [this.statusCounts = const {
    'All': 0,
    'Received': 0,
    'Washing': 0,
    'Ready': 0,
    'Delivered': 0,
  }]);
}

class OrderError extends OrderState {
  final String message;
  OrderError(this.message);
}

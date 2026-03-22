abstract class OrderEvent {}

// Load orders
class LoadOrders extends OrderEvent {}

class LoadDashboardStats extends OrderEvent {}

// Add new order
class AddOrder extends OrderEvent {
  final String customerName;
  final String phoneNumber;
  final String serviceType;
  final int numberOfItems;
  final double pricePerItem;

  AddOrder({
    required this.customerName,
    required this.phoneNumber,
    required this.serviceType,
    required this.numberOfItems,
    required this.pricePerItem,
  });
}

// Update order status
class UpdateOrderStatus extends OrderEvent {
  final int orderId;
  final String newStatus;

  UpdateOrderStatus({
    required this.orderId,
    required this.newStatus,
  });
}

// Search by Name or ID
class SearchOrders extends OrderEvent {
  final String query;
  SearchOrders(this.query);
}

// Filter by order status
class FilterOrders extends OrderEvent {
  final String? status;
  FilterOrders(this.status);
}

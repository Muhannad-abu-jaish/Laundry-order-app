class OrderModel {
  final int? id;
  final String customerName;
  final String phoneNumber;
  final String serviceType;
  final int numberOfItems;
  final double pricePerItem;
  final double totalPrice;
  final String status;
  final String createdAt;

  OrderModel({
    this.id,
    required this.customerName,
    required this.phoneNumber,
    required this.serviceType,
    required this.numberOfItems,
    required this.pricePerItem,
    required this.totalPrice,
    this.status = 'Received',
    required this.createdAt,
  });

  // Form map to object , get from SQLite
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'],
      customerName: map['customer_name'],
      phoneNumber: map['phone_number'],
      serviceType: map['service_type'],
      numberOfItems: map['number_of_items'],
      pricePerItem: map['price_per_item'],
      totalPrice: map['total_price'],
      status: map['status'],
      createdAt: map['created_at'],
    );
  }

  // From object to map , insert to SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_name': customerName,
      'phone_number': phoneNumber,
      'service_type': serviceType,
      'number_of_items': numberOfItems,
      'price_per_item': pricePerItem,
      'total_price': totalPrice,
      'status': status,
      'created_at': createdAt,
    };
  }

  // Another way to  update the status in UI
  OrderModel copyWith({String? status}) {
    return OrderModel(
      id: id,
      customerName: customerName,
      phoneNumber: phoneNumber,
      serviceType: serviceType,
      numberOfItems: numberOfItems,
      pricePerItem: pricePerItem,
      totalPrice: totalPrice,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}

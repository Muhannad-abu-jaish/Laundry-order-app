import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../controller/bloc/order_bloc.dart';
import '../../controller/bloc/order_event.dart';
import '../../data/models/order_model.dart';


class OrderCard extends StatelessWidget {
  final OrderModel order;
  const OrderCard({super.key, required this.order});

  Color _statusColor() {
    switch (order.status) {
      case 'Received':
        return Colors.orange;
      case 'Washing':
        return Colors.blue;
      case 'Ready':
        return Colors.green;
      case 'Delivered':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  // الحالة التالية في الـ Flow
  String? _nextStatus() {
    switch (order.status) {
      case 'Received':
        return 'Washing';
      case 'Washing':
        return 'Ready';
      case 'Ready':
        return 'Delivered';
      default:
        return null; // Delivered = نهاية الـ Flow
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final String? next = _nextStatus();

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withRed(1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // الشريط الأحمر على اليسار
            Container(
              width: screenWidth * 0.012,
              decoration: const BoxDecoration(
                color: Color(0xFFD32F2F),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),

            // محتوى الكارد
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.035),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // اسم العميل
                    Text(
                      order.customerName,
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    Divider(height: screenHeight * 0.018),

                    // Order ID
                    Row(
                      children: [
                        Text(
                          'Order #: ',
                          style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: screenWidth * 0.033),
                        ),
                        Text(
                          '${order.id}',
                          style: TextStyle(
                            color: const Color(0xFFD32F2F),
                            fontWeight: FontWeight.bold,
                            fontSize: screenWidth * 0.033,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.004),

                    // Phone
                    Text(
                      'Phone: ${order.phoneNumber}',
                      style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: screenWidth * 0.033),
                    ),
                    SizedBox(height: screenHeight * 0.004),

                    // Service
                    Text(
                      'Service: ${order.serviceType}',
                      style: TextStyle(
                          color: Colors.black87,
                          fontSize: screenWidth * 0.033),
                    ),
                    SizedBox(height: screenHeight * 0.012),

                    // Status Badge + Price + زر التحديث
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Status Badge — قابل للضغط لتحديث الحالة
                        GestureDetector(
                          onDoubleTap: next == null
                              ? null
                              : () {
                            context.read<OrderBloc>().add(
                              UpdateOrderStatus(
                                orderId: order.id!,
                                newStatus: next,
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.035,
                              vertical: screenHeight * 0.007,
                            ),
                            decoration: BoxDecoration(
                              color: _statusColor(),
                              borderRadius:
                              BorderRadius.circular(screenWidth * 0.05),
                            ),
                            child: Text(
                              order.status,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: screenWidth * 0.03,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        // Total Price
                        Text(
                          '\$${order.totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: screenWidth * 0.045,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ],
                    ),

                    // تلميح للضغط على الحالة
                    if (next != null)
                      Padding(
                        padding: EdgeInsets.only(top: screenHeight * 0.006),
                        child: Text(
                          'Double Tap status to update → $next',
                          style: TextStyle(
                            fontSize: screenWidth * 0.028,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

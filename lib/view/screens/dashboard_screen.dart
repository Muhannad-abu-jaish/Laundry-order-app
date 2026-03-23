import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../controller/bloc/order_bloc.dart';
import '../../controller/bloc/order_event.dart';
import '../../controller/bloc/order_state.dart';


class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;

    context.read<OrderBloc>().add(LoadDashboardStats());

    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD32F2F),
        title: Text(
          'Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: sw * 0.05,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        toolbarHeight: sh * 0.07,
      ),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          if (state is OrderLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFD32F2F)),
            );
          }

          if (state is OrderError) {
            return Center(child: Text(state.message));
          }

          if (state is DashboardStatsLoaded) {
            // بعد ما يحمّل الإحصائيات، احمّل الـ status counts
            context.read<OrderBloc>().add(LoadOrders());
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFD32F2F)),
            );
          }

          if (state is OrdersLoaded) {
            final counts = state.statusCounts;
            final totalOrders = counts['All'] ?? 0;
            final totalRevenue = state.orders
                .fold<double>(0, (sum, o) => sum + o.totalPrice);

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: sw * 0.04,
                vertical: sh * 0.025,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  Row(
                    children: [
                      _buildSummaryCard(
                        icon: Icons.receipt_long,
                        label: 'Total Orders',
                        value: '$totalOrders',
                        color: const Color(0xFFD32F2F),
                        sw: sw,
                        sh: sh,
                      ),
                      SizedBox(width: sw * 0.04),
                      _buildSummaryCard(
                        icon: Icons.attach_money,
                        label: 'Total Revenue',
                        value: '${totalRevenue.toStringAsFixed(2)} KWD',
                        color: Colors.green.shade700,
                        sw: sw,
                        sh: sh,
                      ),
                    ],
                  ),

                  SizedBox(height: sh * 0.03),

                  // Status Breakdown Title
                  Text(
                    'Orders by Status',
                    style: TextStyle(
                      fontSize: sw * 0.045,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  SizedBox(height: sh * 0.015),

                  // Status Cards
                  _buildStatusRow(
                    label: 'Received',
                    count: counts['Received'] ?? 0,
                    total: totalOrders,
                    color: Colors.orange,
                    icon: Icons.inbox,
                    sw: sw,
                    sh: sh,
                  ),
                  _buildStatusRow(
                    label: 'Washing',
                    count: counts['Washing'] ?? 0,
                    total: totalOrders,
                    color: Colors.blue,
                    icon: Icons.local_laundry_service,
                    sw: sw,
                    sh: sh,
                  ),
                  _buildStatusRow(
                    label: 'Ready',
                    count: counts['Ready'] ?? 0,
                    total: totalOrders,
                    color: Colors.purple,
                    icon: Icons.check_circle_outline,
                    sw: sw,
                    sh: sh,
                  ),
                  _buildStatusRow(
                    label: 'Delivered',
                    count: counts['Delivered'] ?? 0,
                    total: totalOrders,
                    color: Colors.green,
                    icon: Icons.delivery_dining,
                    sw: sw,
                    sh: sh,
                  ),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required double sw,
    required double sh,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: sw * 0.04,
          vertical: sh * 0.025,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sw * 0.04),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withRed(1),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: sw * 0.08),
            SizedBox(height: sh * 0.01),
            Text(
              value,
              style: TextStyle(
                fontSize: sw * 0.055,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: sw * 0.033,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow({
    required String label,
    required int count,
    required int total,
    required Color color,
    required IconData icon,
    required double sw,
    required double sh,
  }) {
    final double percent = total == 0 ? 0 : count / total;

    return Container(
      margin: EdgeInsets.only(bottom: sh * 0.015),
      padding: EdgeInsets.symmetric(
        horizontal: sw * 0.04,
        vertical: sh * 0.02,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sw * 0.04),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withRed(1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: sw * 0.06),
                  SizedBox(width: sw * 0.03),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: sw * 0.04,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              Text(
                '$count orders',
                style: TextStyle(
                  fontSize: sw * 0.038,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: sh * 0.01),
          ClipRRect(
            borderRadius: BorderRadius.circular(sw * 0.02),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: sh * 0.012,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

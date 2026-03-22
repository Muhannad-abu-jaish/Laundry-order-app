import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../controller/bloc/order_bloc.dart';
import '../../controller/bloc/order_event.dart';
import '../../controller/bloc/order_state.dart';
import '../widget/order_card.dart';
import 'add_order_screen.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedFilter;
  final List<String> _filters = ['All', 'Received', 'Washing', 'Ready', 'Delivered'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double horizontalPadding = screenWidth * 0.04;
    final double topPadding = screenHeight * 0.02;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD32F2F),
        title: Text(
          'Order List',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.05,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        toolbarHeight: screenHeight * 0.07,
      ),
      body: Column(
        children: [
          // Search Field
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              topPadding,
              horizontalPadding,
              screenHeight * 0.01,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                if (value.isEmpty) {
                  context.read<OrderBloc>().add(LoadOrders());
                } else {
                  context.read<OrderBloc>().add(SearchOrders(value));
                }
              },
              decoration: InputDecoration(
                hintText: 'Search by name or order ID...',
                hintStyle: TextStyle(fontSize: screenWidth * 0.035),
                prefixIcon: Icon(Icons.search,
                    color: Colors.grey, size: screenWidth * 0.055),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(
                    vertical: screenHeight * 0.015),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filter Chips
          BlocBuilder<OrderBloc, OrderState>(
            builder: (context, state) {
    final Map<String, int> counts;
     if (state is OrdersLoaded) {
    counts = state.statusCounts;
    } else {
       counts = {
         'All': 0,
         'Received': 0,
         'Washing': 0,
         'Ready': 0,
         'Delivered': 0,
       };
     }

              return SizedBox(
                height: screenHeight * 0.06,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  itemCount: _filters.length,
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final isSelected = _selectedFilter == null
                        ? filter == 'All'
                        : filter == _selectedFilter;
                    final count = counts[filter] ?? 0;

                    return Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.01),
                      child: ChoiceChip(
                        label: Text(
                          '$filter ($count)',
                          style: TextStyle(fontSize: screenWidth * 0.032),
                        ),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            _selectedFilter =
                            filter == 'All' ? null : filter;
                            _searchController.clear();
                          });
                          if (filter == 'All') {
                            context.read<OrderBloc>().add(LoadOrders());
                          } else {
                            context
                                .read<OrderBloc>()
                                .add(FilterOrders(filter));
                          }
                        },
                        selectedColor: const Color(0xFFD32F2F),
                        labelStyle: TextStyle(
                          color:
                          isSelected ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(screenWidth * 0.05),
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFFD32F2F)
                                : Colors.grey.shade300,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),

          SizedBox(height: screenHeight * 0.01),

          // Orders List
          Expanded(
            child: BlocBuilder<OrderBloc, OrderState>(
              builder: (context, state) {
                if (state is OrderLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFFD32F2F)),
                  );
                }
                if (state is OrderError) {
                  return Center(child: Text(state.message));
                }
                if (state is OrdersLoaded) {
                  if (state.orders.isEmpty) {
                    return Center(
                      child: Text(
                        'No orders found',
                        style: TextStyle(
                            color: Colors.grey,
                            fontSize: screenWidth * 0.04),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding),
                    itemCount: state.orders.length,
                    itemBuilder: (context, index) {
                      return OrderCard(order: state.orders[index]);
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFD32F2F),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddOrderScreen()),
          );
        },
        child: Icon(Icons.add, color: Colors.white, size: screenWidth * 0.07),
      ),
    );
  }
}

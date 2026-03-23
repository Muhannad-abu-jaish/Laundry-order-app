import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/database/database_helper.dart';
import '../../data/models/order_model.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  OrderBloc() : super(OrderInitial()) {

    // Get All Orders
    on<LoadOrders>((event, emit) async {
      emit(OrderLoading());
      try {
        final orders = await _db.getAllOrders();
        final counts = await _db.getStatusCounts();
        emit(OrdersLoaded(orders, counts));
      } catch (e) {
        emit(OrderError('Loading orders failed'));
      }
    });

    // Add new order
    on<AddOrder>((event, emit) async {
      try {
        final order = OrderModel(
          customerName: event.customerName,
          phoneNumber: event.phoneNumber,
          serviceType: event.serviceType,
          numberOfItems: event.numberOfItems,
          pricePerItem: event.pricePerItem,
          totalPrice: event.numberOfItems * event.pricePerItem,
          createdAt: DateTime.now().toIso8601String(),
        );
        await _db.insertOrder(order);
        final orders = await _db.getAllOrders();
        final counts = await _db.getStatusCounts();
        emit(OrdersLoaded(orders, counts));
      } catch (e) {
        emit(OrderError('Add order failed'));
      }
    });

    // Get dashboard stats
    on<LoadDashboardStats>((event, emit) async {
      emit(OrderLoading());
      try {
        final stats = await _db.getDashboardStats();
        emit(DashboardStatsLoaded(
          totalOrders: stats['totalOrders'],
          totalRevenue: stats['totalRevenue'],
        ));
      } catch (e) {
        emit(OrderError('فشل تحميل الإحصائيات'));
      }
    });


    // Update order status
    on<UpdateOrderStatus>((event, emit) async {
      try {
        await _db.updateOrderStatus(event.orderId, event.newStatus);
        final orders = await _db.getAllOrders();
        final counts = await _db.getStatusCounts();
        emit(OrdersLoaded(orders, counts));
      } catch (e) {
        emit(OrderError('Update order status failed'));
      }
    });

    // Search by Name or ID
    on<SearchOrders>((event, emit) async {
      emit(OrderLoading());
      try {
        final orders = await _db.searchOrders(event.query);
        final counts = await _db.getStatusCounts();
        emit(OrdersLoaded(orders, counts));
      } catch (e) {
        emit(OrderError('Search orders failed'));
      }
    });

    // Filter orders
    on<FilterOrders>((event, emit) async {
      //emit(OrderLoading());
      try {
        final orders = event.status == null
            ? await _db.getAllOrders()
            : await _db.filterByStatus(event.status!);
        final counts = await _db.getStatusCounts();
        emit(OrdersLoaded(orders, counts));
      } catch (e) {
        emit(OrderError('Filter orders failed'));
      }
    });
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class OrdersState {
  final List<OrderModel> allOrders;
  final List<OrderModel> myOrders;
  final bool isLoading;
  final String? error;

  const OrdersState({
    this.allOrders = const [],
    this.myOrders = const [],
    this.isLoading = false,
    this.error,
  });

  OrdersState copyWith({
    List<OrderModel>? allOrders,
    List<OrderModel>? myOrders,
    bool? isLoading,
    String? error,
  }) {
    return OrdersState(
      allOrders: allOrders ?? this.allOrders,
      myOrders: myOrders ?? this.myOrders,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class OrdersNotifier extends StateNotifier<OrdersState> {
  final ApiService _apiService;

  OrdersNotifier(this._apiService) : super(const OrdersState()) {
    loadOrders();
  }

  Future<void> loadOrders() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // Mock data - replace with actual API calls
      final allOrders = _getMockOrders();
      final myOrders = allOrders.where((order) => order.assignedPickerId == 'current_user_id').toList();
      
      state = state.copyWith(
        allOrders: allOrders,
        myOrders: myOrders,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refresh() async {
    await loadOrders();
  }

  List<OrderModel> _getMockOrders() {
    return [
      OrderModel(
        id: '1',
        orderNumber: 'ORD-001',
        customerName: 'Acme Corporation',
        status: 'PENDING',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        dueDate: DateTime.now().add(const Duration(days: 1)),
        assignedPickerId: 'current_user_id',
        priority: 'HIGH',
        items: [
          const OrderItem(
            id: '1',
            productName: 'Widget A',
            productSku: 'WDG-001',
            quantity: 10,
            location: 'A1-B2-C3',
          ),
          const OrderItem(
            id: '2',
            productName: 'Widget B',
            productSku: 'WDG-002',
            quantity: 5,
            location: 'A2-B1-C4',
          ),
        ],
        notes: 'Handle with care - fragile items',
      ),
      OrderModel(
        id: '2',
        orderNumber: 'ORD-002',
        customerName: 'Tech Solutions Inc',
        status: 'PICKING',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        dueDate: DateTime.now().add(const Duration(days: 2)),
        assignedPickerId: 'current_user_id',
        priority: 'NORMAL',
        items: [
          const OrderItem(
            id: '3',
            productName: 'Gadget X',
            productSku: 'GDG-001',
            quantity: 3,
            pickedQuantity: 2,
            location: 'B1-A2-C1',
          ),
        ],
      ),
      OrderModel(
        id: '3',
        orderNumber: 'ORD-003',
        customerName: 'Global Industries',
        status: 'PENDING',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        dueDate: DateTime.now().add(const Duration(hours: 6)),
        priority: 'URGENT',
        items: [
          const OrderItem(
            id: '4',
            productName: 'Component Z',
            productSku: 'CMP-001',
            quantity: 20,
            location: 'C1-D2-E3',
          ),
        ],
        notes: 'Rush order - customer waiting',
      ),
      OrderModel(
        id: '4',
        orderNumber: 'ORD-004',
        customerName: 'Small Business Co',
        status: 'PICKED',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        items: [
          const OrderItem(
            id: '5',
            productName: 'Item Y',
            productSku: 'ITM-001',
            quantity: 2,
            pickedQuantity: 2,
            location: 'A3-B3-C2',
          ),
        ],
      ),
    ];
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, OrdersState>(
  (ref) => OrdersNotifier(ref.read(apiServiceProvider)),
);
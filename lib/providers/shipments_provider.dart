import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/shipment_model.dart';
import '../services/api_service.dart';

class ShipmentsState {
  final List<ShipmentModel> allShipments;
  final List<ShipmentModel> myShipments;
  final bool isLoading;
  final String? error;

  const ShipmentsState({
    this.allShipments = const [],
    this.myShipments = const [],
    this.isLoading = false,
    this.error,
  });

  ShipmentsState copyWith({
    List<ShipmentModel>? allShipments,
    List<ShipmentModel>? myShipments,
    bool? isLoading,
    String? error,
  }) {
    return ShipmentsState(
      allShipments: allShipments ?? this.allShipments,
      myShipments: myShipments ?? this.myShipments,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ShipmentsNotifier extends StateNotifier<ShipmentsState> {
  final ApiService _apiService;

  ShipmentsNotifier(this._apiService) : super(const ShipmentsState()) {
    loadShipments();
  }

  Future<void> loadShipments() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // Mock data - replace with actual API calls
      final allShipments = _getMockShipments();
      final myShipments = allShipments.where((shipment) => shipment.assignedStorerId == 'current_user_id').toList();
      
      state = state.copyWith(
        allShipments: allShipments,
        myShipments: myShipments,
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
    await loadShipments();
  }

  List<ShipmentModel> _getMockShipments() {
    return [
      ShipmentModel(
        id: '1',
        shipmentNumber: 'SHP-001',
        supplierName: 'Global Suppliers Inc',
        status: 'ARRIVED',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        expectedDate: DateTime.now().add(const Duration(hours: 2)),
        assignedStorerId: 'current_user_id',
        priority: 'HIGH',
        items: [
          const ShipmentItem(
            id: '1',
            productName: 'Component A',
            productSku: 'CMP-A001',
            quantity: 50,
            assignedLocation: 'Zone A - Rack 1',
          ),
          const ShipmentItem(
            id: '2',
            productName: 'Component B',
            productSku: 'CMP-B001',
            quantity: 30,
            assignedLocation: 'Zone A - Rack 2',
          ),
        ],
        notes: 'Temperature sensitive items - store in climate controlled area',
      ),
      ShipmentModel(
        id: '2',
        shipmentNumber: 'SHP-002',
        supplierName: 'Tech Parts Ltd',
        status: 'STORING',
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        expectedDate: DateTime.now().subtract(const Duration(hours: 1)),
        assignedStorerId: 'current_user_id',
        priority: 'NORMAL',
        items: [
          const ShipmentItem(
            id: '3',
            productName: 'Electronic Module',
            productSku: 'ELM-001',
            quantity: 20,
            storedQuantity: 15,
            assignedLocation: 'Zone B - Rack 3',
            currentLocation: 'Zone B - Rack 3',
          ),
        ],
      ),
      ShipmentModel(
        id: '3',
        shipmentNumber: 'SHP-003',
        supplierName: 'Industrial Materials Co',
        status: 'IN_TRANSIT',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        expectedDate: DateTime.now().add(const Duration(hours: 12)),
        priority: 'URGENT',
        items: [
          const ShipmentItem(
            id: '4',
            productName: 'Heavy Machinery Part',
            productSku: 'HMP-001',
            quantity: 5,
            assignedLocation: 'Zone C - Floor Storage',
          ),
        ],
        notes: 'Requires forklift for handling',
      ),
      ShipmentModel(
        id: '4',
        shipmentNumber: 'SHP-004',
        supplierName: 'Office Supplies Direct',
        status: 'STORED',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        items: [
          const ShipmentItem(
            id: '5',
            productName: 'Office Supplies Bundle',
            productSku: 'OSB-001',
            quantity: 100,
            storedQuantity: 100,
            assignedLocation: 'Zone D - Shelf 1',
            currentLocation: 'Zone D - Shelf 1',
          ),
        ],
      ),
      ShipmentModel(
        id: '5',
        shipmentNumber: 'SHP-005',
        supplierName: 'Raw Materials Inc',
        status: 'ARRIVED',
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        expectedDate: DateTime.now(),
        priority: 'HIGH',
        items: [
          const ShipmentItem(
            id: '6',
            productName: 'Raw Material X',
            productSku: 'RMX-001',
            quantity: 200,
            assignedLocation: 'Zone E - Bulk Storage',
          ),
          const ShipmentItem(
            id: '7',
            productName: 'Raw Material Y',
            productSku: 'RMY-001',
            quantity: 150,
            assignedLocation: 'Zone E - Bulk Storage',
          ),
        ],
        notes: 'Urgent production requirement',
      ),
    ];
  }
}

final shipmentsProvider = StateNotifierProvider<ShipmentsNotifier, ShipmentsState>(
  (ref) => ShipmentsNotifier(ref.read(apiServiceProvider)),
);
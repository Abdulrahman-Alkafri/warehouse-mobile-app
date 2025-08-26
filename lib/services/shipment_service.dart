import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/shipment_model.dart';
import 'api_service.dart';

class ShipmentService {
  final ApiService _apiService;

  ShipmentService(this._apiService);

  /// Get all shipments assigned to the current user (storer)
  Future<List<ShipmentModel>> getMyShipments() async {
    try {
      final response = await _apiService.get('/api/shipments');
      final data = response.data;
      
      if (data['content'] != null) {
        return (data['content'] as List)
            .map((json) => ShipmentModel.fromJson(json))
            .where((shipment) => shipment.status == 'ASSIGNED') // Only assigned shipments
            .toList();
      }
      return [];
    } catch (e) {
      print('Error fetching shipments: $e');
      rethrow;
    }
  }

  /// Get shipment details by ID
  Future<ShipmentModel> getShipmentById(String id) async {
    try {
      final response = await _apiService.get('/api/shipments/$id');
      return ShipmentModel.fromJson(response.data);
    } catch (e) {
      print('Error fetching shipment $id: $e');
      rethrow;
    }
  }

  /// Mark shipment as stored (completed)
  Future<ShipmentModel> markAsStored(String shipmentId) async {
    try {
      final response = await _apiService.put('/api/shipments/$shipmentId/stored');
      return ShipmentModel.fromJson(response.data);
    } catch (e) {
      print('Error marking shipment as stored: $e');
      rethrow;
    }
  }
}

final shipmentServiceProvider = Provider<ShipmentService>((ref) {
  final apiService = ref.read(apiServiceProvider);
  return ShipmentService(apiService);
});

/// Provider for fetching assigned shipments
final assignedShipmentsProvider = FutureProvider<List<ShipmentModel>>((ref) async {
  final shipmentService = ref.read(shipmentServiceProvider);
  return await shipmentService.getMyShipments();
});

/// Provider for fetching a specific shipment by ID
final shipmentByIdProvider = FutureProvider.family<ShipmentModel, String>((ref, id) async {
  final shipmentService = ref.read(shipmentServiceProvider);
  return await shipmentService.getShipmentById(id);
});
class ShipmentModel {
  final String id;
  final String shipmentNumber;
  final String supplierName;
  final String status;
  final DateTime createdAt;
  final DateTime? expectedDate;
  final List<ShipmentItem> items;
  final String? assignedStorerId;
  final String priority;
  final String? notes;

  const ShipmentModel({
    required this.id,
    required this.shipmentNumber,
    required this.supplierName,
    required this.status,
    required this.createdAt,
    this.expectedDate,
    required this.items,
    this.assignedStorerId,
    this.priority = 'NORMAL',
    this.notes,
  });

  bool get isAssigned => assignedStorerId != null;
  bool get isUrgent => priority == 'HIGH' || priority == 'URGENT';
  bool get canMarkAsStored => status == 'ASSIGNED' && isAssigned;
  bool get isIncoming => status == 'PENDING' || status == 'ASSIGNED';
  
  String get statusDisplay {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return 'Pending';
      case 'ASSIGNED':
        return 'Assigned to You';
      case 'STORED':
        return 'Completed';
      default:
        return status;
    }
  }

  factory ShipmentModel.fromJson(Map<String, dynamic> json) {
    return ShipmentModel(
      id: json['id']?.toString() ?? '',
      shipmentNumber: json['shipmentNumber'] ?? '',
      supplierName: json['supplierName'] ?? '',
      status: json['status'] ?? 'PENDING',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      expectedDate: json['expectedDate'] != null ? DateTime.tryParse(json['expectedDate']) : null,
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => ShipmentItem.fromJson(item))
          .toList() ?? [],
      assignedStorerId: json['storerId']?.toString(),
      priority: json['priority'] ?? 'NORMAL',
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shipment_number': shipmentNumber,
      'supplier_name': supplierName,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'expected_date': expectedDate?.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'assigned_storer_id': assignedStorerId,
      'priority': priority,
      'notes': notes,
    };
  }
}

class ShipmentItem {
  final String id;
  final String productName;
  final String productSku;
  final int quantity;
  final int storedQuantity;
  final String? assignedLocation;
  final String? currentLocation;

  const ShipmentItem({
    required this.id,
    required this.productName,
    required this.productSku,
    required this.quantity,
    this.storedQuantity = 0,
    this.assignedLocation,
    this.currentLocation,
  });

  bool get isFullyStored => storedQuantity >= quantity;
  double get storeProgress => quantity > 0 ? storedQuantity / quantity : 0.0;

  factory ShipmentItem.fromJson(Map<String, dynamic> json) {
    return ShipmentItem(
      id: json['id']?.toString() ?? '',
      productName: json['productName'] ?? '',
      productSku: json['productSku'] ?? '',
      quantity: json['quantity'] ?? 0,
      storedQuantity: json['storedQuantity'] ?? 0,
      assignedLocation: json['assignedLocation'],
      currentLocation: json['currentLocation'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_name': productName,
      'product_sku': productSku,
      'quantity': quantity,
      'stored_quantity': storedQuantity,
      'assigned_location': assignedLocation,
      'current_location': currentLocation,
    };
  }
}
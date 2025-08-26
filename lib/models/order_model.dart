class OrderModel {
  final String id;
  final String orderNumber;
  final String customerName;
  final String status;
  final DateTime createdAt;
  final DateTime? dueDate;
  final List<OrderItem> items;
  final String? assignedPickerId;
  final String priority;
  final String? notes;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.status,
    required this.createdAt,
    this.dueDate,
    required this.items,
    this.assignedPickerId,
    this.priority = 'NORMAL',
    this.notes,
  });

  bool get isAssigned => assignedPickerId != null;
  bool get isUrgent => priority == 'HIGH' || priority == 'URGENT';
  bool get isOverdue => dueDate != null && DateTime.now().isAfter(dueDate!);
  
  String get statusDisplay {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return 'Pending';
      case 'PICKING':
        return 'In Progress';
      case 'PICKED':
        return 'Completed';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString() ?? '',
      orderNumber: json['order_number'] ?? '',
      customerName: json['customer_name'] ?? '',
      status: json['status'] ?? 'PENDING',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      dueDate: json['due_date'] != null ? DateTime.tryParse(json['due_date']) : null,
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item))
          .toList() ?? [],
      assignedPickerId: json['assigned_picker_id']?.toString(),
      priority: json['priority'] ?? 'NORMAL',
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'customer_name': customerName,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'assigned_picker_id': assignedPickerId,
      'priority': priority,
      'notes': notes,
    };
  }
}

class OrderItem {
  final String id;
  final String productName;
  final String productSku;
  final int quantity;
  final int pickedQuantity;
  final String? location;

  const OrderItem({
    required this.id,
    required this.productName,
    required this.productSku,
    required this.quantity,
    this.pickedQuantity = 0,
    this.location,
  });

  bool get isFullyPicked => pickedQuantity >= quantity;
  double get pickProgress => quantity > 0 ? pickedQuantity / quantity : 0.0;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id']?.toString() ?? '',
      productName: json['product_name'] ?? '',
      productSku: json['product_sku'] ?? '',
      quantity: json['quantity'] ?? 0,
      pickedQuantity: json['picked_quantity'] ?? 0,
      location: json['location'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_name': productName,
      'product_sku': productSku,
      'quantity': quantity,
      'picked_quantity': pickedQuantity,
      'location': location,
    };
  }
}
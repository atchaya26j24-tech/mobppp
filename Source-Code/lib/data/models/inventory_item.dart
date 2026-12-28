import 'package:dropora/data/models/relief_request.dart';
import 'package:material_ui/material_ui.dart';

enum StockLevel {
  outOfStock,
  low,
  adequate;

  String get label => switch (this) {
        StockLevel.outOfStock => 'Out of stock',
        StockLevel.low => 'Low stock',
        StockLevel.adequate => 'In stock',
      };
}

@immutable
class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.reorderThreshold,
    required this.location,
    this.lastUpdated,
  });

  final String id;
  final String name;
  final ReliefCategory category;
  final int quantity;
  final String unit;
  final int reorderThreshold;
  final String location;
  final DateTime? lastUpdated;

  StockLevel get stockLevel {
    if (quantity <= 0) return StockLevel.outOfStock;
    if (quantity <= reorderThreshold) return StockLevel.low;
    return StockLevel.adequate;
  }

  InventoryItem copyWith({
    String? id,
    String? name,
    ReliefCategory? category,
    int? quantity,
    String? unit,
    int? reorderThreshold,
    String? location,
    DateTime? lastUpdated,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      reorderThreshold: reorderThreshold ?? this.reorderThreshold,
      location: location ?? this.location,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

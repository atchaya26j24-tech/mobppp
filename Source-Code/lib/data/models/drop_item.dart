import 'package:flutter/foundation.dart';

enum ItemPriority {
  low,
  medium,
  high;

  String get label => switch (this) {
        ItemPriority.low => 'Low',
        ItemPriority.medium => 'Medium',
        ItemPriority.high => 'High',
      };
}

@immutable
class DropItem {
  const DropItem({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.category = 'General',
    this.priority = ItemPriority.medium,
  });

  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final String category;
  final ItemPriority priority;

  DropItem copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    String? category,
    ItemPriority? priority,
  }) {
    return DropItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      priority: priority ?? this.priority,
    );
  }
}

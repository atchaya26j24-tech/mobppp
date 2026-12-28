import 'package:flutter/foundation.dart';

@immutable
class DropItem {
  const DropItem({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final bool isCompleted;

  DropItem copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
  }) {
    return DropItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

import 'package:material_ui/material_ui.dart';

enum SyncOperationType {
  create,
  update,
  delete;

  String get label => switch (this) {
        SyncOperationType.create => 'Create',
        SyncOperationType.update => 'Update',
        SyncOperationType.delete => 'Delete',
      };
}

enum SyncItemStatus {
  pending,
  syncing,
  synced,
  failed;

  String get label => switch (this) {
        SyncItemStatus.pending => 'Pending',
        SyncItemStatus.syncing => 'Syncing',
        SyncItemStatus.synced => 'Synced',
        SyncItemStatus.failed => 'Failed',
      };
}

@immutable
class SyncQueueItem {
  const SyncQueueItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.summary,
    required this.createdAt,
    this.status = SyncItemStatus.pending,
    this.retryCount = 0,
    this.syncedAt,
    this.lastError,
  });

  final String id;
  final String entityType;
  final String entityId;
  final SyncOperationType operation;
  final String summary;
  final DateTime createdAt;
  final SyncItemStatus status;
  final int retryCount;
  final DateTime? syncedAt;
  final String? lastError;

  String get formattedCreatedAt => _formatTime(createdAt);
  String? get formattedSyncedAt =>
      syncedAt != null ? _formatTime(syncedAt!) : null;

  static String _formatTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  SyncQueueItem copyWith({
    String? id,
    String? entityType,
    String? entityId,
    SyncOperationType? operation,
    String? summary,
    DateTime? createdAt,
    SyncItemStatus? status,
    int? retryCount,
    DateTime? syncedAt,
    String? lastError,
    bool clearError = false,
  }) {
    return SyncQueueItem(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      summary: summary ?? this.summary,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      syncedAt: syncedAt ?? this.syncedAt,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'entityType': entityType,
      'entityId': entityId,
      'operation': operation.name,
      'summary': summary,
      'createdAt': createdAt.toIso8601String(),
      'status': status.name,
      'retryCount': retryCount,
      'syncedAt': syncedAt?.toIso8601String(),
      'lastError': lastError,
    };
  }

  factory SyncQueueItem.fromJson(Map<String, dynamic> json) {
    final opName = json['operation'] as String? ?? SyncOperationType.update.name;
    final statusName = json['status'] as String? ?? SyncItemStatus.pending.name;
    return SyncQueueItem(
      id: json['id'] as String? ?? '',
      entityType: json['entityType'] as String? ?? 'Record',
      entityId: json['entityId'] as String? ?? '',
      operation: SyncOperationType.values.firstWhere(
        (v) => v.name == opName,
        orElse: () => SyncOperationType.update,
      ),
      summary: json['summary'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime(2026, 12, 28, 12, 0),
      status: SyncItemStatus.values.firstWhere(
        (v) => v.name == statusName,
        orElse: () => SyncItemStatus.pending,
      ),
      retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
      syncedAt: json['syncedAt'] != null
          ? DateTime.tryParse(json['syncedAt'] as String)
          : null,
      lastError: json['lastError'] as String?,
    );
  }
}

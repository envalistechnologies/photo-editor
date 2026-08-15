import 'history_enums.dart';
import 'history_item.dart';

class HistorySession {
  final String id;
  final HistoryOperationType operationType;
  final DateTime createdAt;
  final int itemCount;
  final int successCount;
  final int failedCount;
  final int totalOriginalBytes;
  final int totalOutputBytes;

  // Not mapped to a column natively, but loaded sequentially
  final List<HistoryItem> items;

  const HistorySession({
    required this.id,
    required this.operationType,
    required this.createdAt,
    required this.itemCount,
    required this.successCount,
    required this.failedCount,
    required this.totalOriginalBytes,
    required this.totalOutputBytes,
    this.items = const [],
  });

  int get totalSavedBytes {
    final diff = totalOriginalBytes - totalOutputBytes;
    return diff > 0 ? diff : 0;
  }

  double get savingsPercentage {
    if (totalOriginalBytes == 0) return 0.0;
    final diff = totalOriginalBytes - totalOutputBytes;
    if (diff <= 0) return 0.0;
    return (diff / totalOriginalBytes) * 100.0;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'operation_type': operationType.name,
      'created_at': createdAt.millisecondsSinceEpoch,
      'item_count': itemCount,
      'success_count': successCount,
      'failed_count': failedCount,
      'total_original_bytes': totalOriginalBytes,
      'total_output_bytes': totalOutputBytes,
    };
  }

  factory HistorySession.fromMap(
    Map<String, dynamic> map, {
    List<HistoryItem> items = const [],
  }) {
    return HistorySession(
      id: map['id'],
      operationType: HistoryOperationType.fromString(map['operation_type']),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      itemCount: map['item_count'],
      successCount: map['success_count'],
      failedCount: map['failed_count'],
      totalOriginalBytes: map['total_original_bytes'],
      totalOutputBytes: map['total_output_bytes'],
      items: items,
    );
  }
}

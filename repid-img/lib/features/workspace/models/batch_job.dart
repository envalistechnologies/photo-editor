import '../../compress/models/selected_image.dart';

enum BatchJobStatus {
  queued,
  processing,
  completed,
  partiallyFailed,
  failed,
  cancelled,
}

class BatchJobItem {
  final SelectedImage source;
  String status; // 'pending', 'processing', 'success', 'failed', 'cancelled'
  String? outputPath;
  int? outputSizeBytes;
  String? errorMessage;
  double progress;

  BatchJobItem({
    required this.source,
    this.status = 'pending',
    this.outputPath,
    this.outputSizeBytes,
    this.errorMessage,
    this.progress = 0.0,
  });
}

class BatchJob {
  final String id;
  final String operationTitle;
  final List<BatchJobItem> items;
  final DateTime startedAt;
  DateTime? completedAt;
  BatchJobStatus status;
  int currentProcessingIndex;

  BatchJob({
    required this.id,
    required this.operationTitle,
    required this.items,
    required this.startedAt,
    this.completedAt,
    this.status = BatchJobStatus.queued,
    this.currentProcessingIndex = 0,
  });

  int get totalCount => items.length;
  int get completedCount => items.where((i) => i.status == 'success').length;
  int get failedCount => items.where((i) => i.status == 'failed').length;
  int get pendingCount => items.where((i) => i.status == 'pending').length;

  double get overallProgress {
    if (items.isEmpty) return 0.0;
    double sum = 0.0;
    for (var item in items) {
      if (item.status == 'success' || item.status == 'failed') {
        sum += 1.0;
      } else if (item.status == 'processing') {
        sum += item.progress;
      }
    }
    return sum / items.length;
  }
}

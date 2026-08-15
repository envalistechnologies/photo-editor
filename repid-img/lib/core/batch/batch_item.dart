import '../../features/compress/models/selected_image.dart';

enum BatchItemStatus {
  queued,
  processing,
  completed,
  failed,
  cancelled,
  skipped,
}

class BatchItem<TResult> {
  final SelectedImage source;
  BatchItemStatus status;
  double progress;
  String? error;
  TResult? result;

  BatchItem({
    required this.source,
    this.status = BatchItemStatus.queued,
    this.progress = 0.0,
    this.error,
    this.result,
  });
}

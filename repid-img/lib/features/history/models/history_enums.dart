enum HistoryOperationType {
  compress('Compress'),
  targetSize('Target Size'),
  resize('Resize'),
  convert('Convert'),
  imageToPdf('Image to PDF'),
  backgroundRemoval('Background Removal'),
  blur('Blur'),
  flip('Flip'),
  rotate('Rotate'),
  crop('Crop');

  final String title;
  const HistoryOperationType(this.title);

  factory HistoryOperationType.fromString(String value) {
    return HistoryOperationType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => HistoryOperationType.compress,
    );
  }
}

enum HistoryItemStatus {
  success('Success'),
  failed('Failed'),
  skipped('Skipped');

  final String title;
  const HistoryItemStatus(this.title);

  factory HistoryItemStatus.fromString(String value) {
    return HistoryItemStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => HistoryItemStatus.failed,
    );
  }
}

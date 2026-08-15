import 'history_enums.dart';

class HistoryItem {
  final String id;
  final String sessionId;
  final String sourceName;
  final String sourcePath;
  final String outputPath;
  final int originalBytes;
  final int outputBytes;
  final int originalWidth;
  final int originalHeight;
  final int outputWidth;
  final int outputHeight;
  final HistoryItemStatus status;
  final String? errorMessage;

  const HistoryItem({
    required this.id,
    required this.sessionId,
    required this.sourceName,
    required this.sourcePath,
    required this.outputPath,
    required this.originalBytes,
    required this.outputBytes,
    required this.originalWidth,
    required this.originalHeight,
    required this.outputWidth,
    required this.outputHeight,
    required this.status,
    this.errorMessage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'source_name': sourceName,
      'source_path': sourcePath,
      'output_path': outputPath,
      'original_bytes': originalBytes,
      'output_bytes': outputBytes,
      'original_width': originalWidth,
      'original_height': originalHeight,
      'output_width': outputWidth,
      'output_height': outputHeight,
      'status': status.name,
      'error_message': errorMessage,
    };
  }

  factory HistoryItem.fromMap(Map<String, dynamic> map) {
    return HistoryItem(
      id: map['id'],
      sessionId: map['session_id'],
      sourceName: map['source_name'],
      sourcePath: map['source_path'],
      outputPath: map['output_path'],
      originalBytes: map['original_bytes'],
      outputBytes: map['output_bytes'],
      originalWidth: map['original_width'],
      originalHeight: map['original_height'],
      outputWidth: map['output_width'],
      outputHeight: map['output_height'],
      status: HistoryItemStatus.fromString(map['status']),
      errorMessage: map['error_message'],
    );
  }
}

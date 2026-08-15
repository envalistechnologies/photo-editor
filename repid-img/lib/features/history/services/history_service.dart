import 'package:uuid/uuid.dart';
import '../../../core/batch/batch_item.dart';
import '../../../core/batch/batch_processor.dart';
import '../../compress/services/compression_service.dart';
import '../../resize/models/resize_result_item.dart';
import '../models/history_enums.dart';
import '../models/history_item.dart';
import '../models/history_session.dart';
import '../repositories/local_history_repository.dart';

class HistoryService {
  static final _uuid = const Uuid();

  static Future<void> saveCompressionBatch(
    BatchProcessor<CompressionResult> processor,
    HistoryOperationType operationType,
  ) async {
    final sessionId = _uuid.v4();
    final now = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    int totalOriginal = 0;
    int totalOutput = 0;
    final List<HistoryItem> items = [];

    for (final item in processor.items) {
      if (item.status == BatchItemStatus.queued ||
          item.status == BatchItemStatus.processing ||
          item.status == BatchItemStatus.skipped) {
        continue;
      }

      // We don't save purely cancelled items without result/error unless they failed
      if (item.status == BatchItemStatus.cancelled &&
          item.result == null &&
          item.error == null) {
        continue;
      }

      HistoryItemStatus historyStatus = HistoryItemStatus.failed;
      int origBytes = item.source.sizeBytes;
      int outBytes = item.source.sizeBytes; // fallback
      String outPath = item.source.path;

      if (item.status == BatchItemStatus.completed && item.result != null) {
        historyStatus = HistoryItemStatus.success;
        outBytes = item.result!.compressedSizeBytes;
        outPath = item.result!.compressedPath;
        successCount++;
      } else {
        historyStatus = HistoryItemStatus.failed;
        failedCount++;
      }

      totalOriginal += origBytes;
      totalOutput += outBytes;

      items.add(
        HistoryItem(
          id: _uuid.v4(),
          sessionId: sessionId,
          sourceName: item.source.name,
          sourcePath: item.source.path,
          outputPath: outPath,
          originalBytes: origBytes,
          outputBytes: outBytes,
          originalWidth: 0, // Not tracked in compression explicitly yet
          originalHeight: 0,
          outputWidth: 0,
          outputHeight: 0,
          status: historyStatus,
          errorMessage: item.error,
        ),
      );
    }

    if (items.isEmpty) return; // Nothing to save

    final session = HistorySession(
      id: sessionId,
      operationType: operationType,
      createdAt: now,
      itemCount: items.length,
      successCount: successCount,
      failedCount: failedCount,
      totalOriginalBytes: totalOriginal,
      totalOutputBytes: totalOutput,
      items: items,
    );

    await LocalHistoryRepository.instance.saveSession(session);
  }

  static Future<void> saveResizeBatch(
    BatchProcessor<ResizeResultItem> processor,
    HistoryOperationType operationType,
  ) async {
    final sessionId = _uuid.v4();
    final now = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    int totalOriginal = 0;
    int totalOutput = 0;
    final List<HistoryItem> items = [];

    for (final item in processor.items) {
      if (item.status == BatchItemStatus.queued ||
          item.status == BatchItemStatus.processing ||
          item.status == BatchItemStatus.skipped) {
        continue;
      }

      if (item.status == BatchItemStatus.cancelled &&
          item.result == null &&
          item.error == null) {
        continue;
      }

      HistoryItemStatus historyStatus = HistoryItemStatus.failed;
      int origBytes = item.source.sizeBytes;
      int outBytes = item.source.sizeBytes;
      String outPath = item.source.path;

      int origW = 0, origH = 0, outW = 0, outH = 0;

      if (item.status == BatchItemStatus.completed && item.result != null) {
        historyStatus = HistoryItemStatus.success;
        outBytes = item.result!.resizedSizeBytes;
        outPath = item.result!.resizedPath;
        origW = item.result!.originalWidth;
        origH = item.result!.originalHeight;
        outW = item.result!.resizedWidth;
        outH = item.result!.resizedHeight;
        successCount++;
      } else {
        historyStatus = HistoryItemStatus.failed;
        failedCount++;
      }

      totalOriginal += origBytes;
      totalOutput += outBytes;

      items.add(
        HistoryItem(
          id: _uuid.v4(),
          sessionId: sessionId,
          sourceName: item.source.name,
          sourcePath: item.source.path,
          outputPath: outPath,
          originalBytes: origBytes,
          outputBytes: outBytes,
          originalWidth: origW,
          originalHeight: origH,
          outputWidth: outW,
          outputHeight: outH,
          status: historyStatus,
          errorMessage: item.error,
        ),
      );
    }

    if (items.isEmpty) return;

    final session = HistorySession(
      id: sessionId,
      operationType: operationType,
      createdAt: now,
      itemCount: items.length,
      successCount: successCount,
      failedCount: failedCount,
      totalOriginalBytes: totalOriginal,
      totalOutputBytes: totalOutput,
      items: items,
    );

    await LocalHistoryRepository.instance.saveSession(session);
  }

  static Future<void> saveSingleOrMultipleOperation({
    required HistoryOperationType operationType,
    required List<HistoryItem> items,
  }) async {
    if (items.isEmpty) return;
    final sessionId = _uuid.v4();
    int successCount = 0;
    int failedCount = 0;
    int totalOriginal = 0;
    int totalOutput = 0;

    final updatedItems = items.map((item) {
      if (item.status == HistoryItemStatus.success) {
        successCount++;
      } else {
        failedCount++;
      }
      totalOriginal += item.originalBytes;
      totalOutput += item.outputBytes;

      return HistoryItem(
        id: item.id.isEmpty ? _uuid.v4() : item.id,
        sessionId: sessionId,
        sourceName: item.sourceName,
        sourcePath: item.sourcePath,
        outputPath: item.outputPath,
        originalBytes: item.originalBytes,
        outputBytes: item.outputBytes,
        originalWidth: item.originalWidth,
        originalHeight: item.originalHeight,
        outputWidth: item.outputWidth,
        outputHeight: item.outputHeight,
        status: item.status,
        errorMessage: item.errorMessage,
      );
    }).toList();

    final session = HistorySession(
      id: sessionId,
      operationType: operationType,
      createdAt: DateTime.now(),
      itemCount: updatedItems.length,
      successCount: successCount,
      failedCount: failedCount,
      totalOriginalBytes: totalOriginal,
      totalOutputBytes: totalOutput,
      items: updatedItems,
    );

    await LocalHistoryRepository.instance.saveSession(session);
  }
}

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../compress/models/compression_settings.dart';
import '../../compress/services/local_compression_service.dart';
import '../../history/models/history_enums.dart';
import '../../history/models/history_item.dart';
import '../../history/models/history_session.dart';
import '../../history/repositories/local_history_repository.dart';
import '../../resize/models/resize_mode.dart';
import '../../resize/models/resize_settings.dart';
import '../../resize/services/image_resize_service.dart';
import '../models/batch_job.dart';
import '../models/batch_operation.dart';
import '../models/image_operation.dart';
import '../models/pipeline_step.dart';
import '../models/workspace_image.dart';
import '../providers/workspace_controller.dart';
import 'blur_service.dart';
import 'image_transform_service.dart';
import 'session_file_manager.dart';

class BatchProcessingService extends ChangeNotifier {
  static final BatchProcessingService instance =
      BatchProcessingService._internal();
  BatchProcessingService._internal();

  BatchJob? _currentJob;
  bool _isCancelled = false;

  BatchJob? get currentJob => _currentJob;
  bool get isProcessing => _currentJob?.status == BatchJobStatus.processing;

  Future<void> runBatchJob({
    required WorkspaceController controller,
    required BatchOperation operation,
    required List<WorkspaceImage> imagesToProcess,
  }) async {
    if (imagesToProcess.isEmpty) return;

    final jobId = const Uuid().v4();
    final jobItems = imagesToProcess.map((img) {
      return BatchJobItem(source: img.sourceImage, status: 'pending');
    }).toList();

    _currentJob = BatchJob(
      id: jobId,
      operationTitle: operation.title,
      items: jobItems,
      startedAt: DateTime.now(),
      status: BatchJobStatus.processing,
    );
    _isCancelled = false;
    notifyListeners();

    final List<HistoryItem> historyItems = [];
    final uuid = const Uuid();

    for (int i = 0; i < imagesToProcess.length; i++) {
      if (_isCancelled) {
        _currentJob?.status = BatchJobStatus.cancelled;
        break;
      }

      final workspaceImage = imagesToProcess[i];
      final jobItem = jobItems[i];

      _currentJob?.currentProcessingIndex = i;
      jobItem.status = 'processing';
      jobItem.progress = 0.1;
      controller.updateImageState(
        workspaceImage.id,
        processingState: ProcessingState.processing,
      );
      notifyListeners();

      try {
        final inputPath = workspaceImage.displayPath;
        String outputPath = '';
        int outputBytes = 0;
        int outWidth = workspaceImage.sourceImage.width;
        int outHeight = workspaceImage.sourceImage.height;

        switch (operation.operation) {
          case ImageOperation.compress:
            final settings =
                operation.parameters['settings'] as CompressionSettings? ??
                const CompressionSettings();
            final result = await LocalCompressionService().compressImage(
              image: workspaceImage.sourceImage.copyWith(path: inputPath),
              settings: settings,
            );
            outputPath = result.compressedPath;
            outputBytes = result.compressedSizeBytes;
            break;

          case ImageOperation.resize:
            final settings =
                operation.parameters['settings'] as ResizeSettings? ??
                const ResizeSettings(mode: ResizeMode.custom);
            final result = await LocalImageResizeService().resizeImage(
              image: workspaceImage.sourceImage.copyWith(path: inputPath),
              settings: settings,
            );
            outputPath = result.resizedPath;
            outputBytes = result.resizedSizeBytes;
            outWidth = result.resizedWidth;
            outHeight = result.resizedHeight;
            break;

          case ImageOperation.flip:
            final isHorizontal =
                operation.parameters['horizontal'] as bool? ?? true;
            final result = await ImageTransformService().flipImage(
              image: workspaceImage.sourceImage.copyWith(path: inputPath),
              flipHorizontal: isHorizontal,
              flipVertical: !isHorizontal,
            );
            outputPath = result.outputPath;
            outputBytes = result.sizeBytes;
            outWidth = result.width;
            outHeight = result.height;
            break;

          case ImageOperation.rotate:
            final degrees = operation.parameters['degrees'] as int? ?? 90;
            final result = await ImageTransformService().rotateImage(
              image: workspaceImage.sourceImage.copyWith(path: inputPath),
              angleDegrees: degrees,
            );
            outputPath = result.outputPath;
            outputBytes = result.sizeBytes;
            outWidth = result.width;
            outHeight = result.height;
            break;

          case ImageOperation.blur:
            final strength =
                operation.parameters['strength'] as double? ?? 50.0;
            final result = await BlurService().applyWholeImageBlur(
              image: workspaceImage.sourceImage.copyWith(path: inputPath),
              strength: strength.round(),
            );
            outputPath = result.outputPath;
            outputBytes = result.sizeBytes;
            outWidth = result.width;
            outHeight = result.height;
            break;

          default:
            throw UnsupportedError('Operation not supported in batch mode');
        }

        if (_isCancelled) {
          jobItem.status = 'cancelled';
          controller.updateImageState(
            workspaceImage.id,
            processingState: ProcessingState.idle,
          );
          break;
        }

        SessionFileManager.instance.trackFile(outputPath);

        jobItem.status = 'success';
        jobItem.outputPath = outputPath;
        jobItem.outputSizeBytes = outputBytes;
        jobItem.progress = 1.0;

        controller.pushPipelineStep(
          workspaceImage.id,
          PipelineStep(
            id: uuid.v4(),
            label: operation.title,
            outputPath: outputPath,
            width: outWidth,
            height: outHeight,
            sizeBytes: outputBytes,
            timestamp: DateTime.now(),
          ),
        );

        historyItems.add(
          HistoryItem(
            id: uuid.v4(),
            sessionId: jobId,
            sourceName: workspaceImage.sourceImage.name,
            sourcePath: workspaceImage.sourceImage.path,
            outputPath: outputPath,
            originalBytes: workspaceImage.sourceImage.sizeBytes,
            outputBytes: outputBytes,
            originalWidth: workspaceImage.sourceImage.width,
            originalHeight: workspaceImage.sourceImage.height,
            outputWidth: outWidth,
            outputHeight: outHeight,
            status: HistoryItemStatus.success,
          ),
        );
      } catch (e) {
        jobItem.status = 'failed';
        jobItem.errorMessage = e.toString();
        controller.updateImageState(
          workspaceImage.id,
          processingState: ProcessingState.error,
          errorMessage: e.toString(),
        );
      }

      notifyListeners();
    }

    _currentJob?.completedAt = DateTime.now();
    if (!_isCancelled) {
      final successCount = _currentJob?.completedCount ?? 0;
      final failedCount = _currentJob?.failedCount ?? 0;
      _currentJob?.status = failedCount == 0
          ? BatchJobStatus.completed
          : (successCount == 0
                ? BatchJobStatus.failed
                : BatchJobStatus.partiallyFailed);
    }

    // Save single batch history record
    if (historyItems.isNotEmpty) {
      final HistoryOperationType histType = _mapOperationToHistoryType(
        operation.operation,
      );
      final int totalOrig = historyItems.fold(
        0,
        (sum, i) => sum + i.originalBytes,
      );
      final int totalOut = historyItems.fold(
        0,
        (sum, i) => sum + i.outputBytes,
      );

      final session = HistorySession(
        id: jobId,
        operationType: histType,
        createdAt: DateTime.now(),
        itemCount: imagesToProcess.length,
        successCount: historyItems.length,
        failedCount: imagesToProcess.length - historyItems.length,
        totalOriginalBytes: totalOrig,
        totalOutputBytes: totalOut,
        items: historyItems,
      );

      await LocalHistoryRepository.instance.saveSession(session);
    }

    notifyListeners();
  }

  void cancelCurrentJob() {
    _isCancelled = true;
    if (_currentJob != null) {
      _currentJob!.status = BatchJobStatus.cancelled;
    }
    notifyListeners();
  }

  Future<int> saveAllSuccessfulResults(Directory targetDir) async {
    if (_currentJob == null) return 0;
    int savedCount = 0;

    for (var item in _currentJob!.items) {
      if (item.status == 'success' && item.outputPath != null) {
        final sourceFile = File(item.outputPath!);
        if (await sourceFile.exists()) {
          final filename = item.source.name;
          final baseName = filename.contains('.')
              ? filename.substring(0, filename.lastIndexOf('.'))
              : filename;
          final ext = filename.contains('.')
              ? filename.substring(filename.lastIndexOf('.'))
              : '.jpg';

          String destPath = '${targetDir.path}/${baseName}_processed$ext';
          int counter = 1;
          while (await File(destPath).exists()) {
            destPath = '${targetDir.path}/${baseName}_processed_$counter$ext';
            counter++;
          }

          await sourceFile.copy(destPath);
          savedCount++;
        }
      }
    }
    return savedCount;
  }

  HistoryOperationType _mapOperationToHistoryType(ImageOperation op) {
    switch (op) {
      case ImageOperation.compress:
        return HistoryOperationType.compress;
      case ImageOperation.resize:
        return HistoryOperationType.resize;
      case ImageOperation.flip:
        return HistoryOperationType.flip;
      case ImageOperation.rotate:
        return HistoryOperationType.rotate;
      case ImageOperation.blur:
        return HistoryOperationType.blur;
      default:
        return HistoryOperationType.compress;
    }
  }
}

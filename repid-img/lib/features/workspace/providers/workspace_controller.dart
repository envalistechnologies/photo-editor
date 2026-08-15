import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/workspace_image.dart';
import '../models/pipeline_step.dart';
import '../services/session_file_manager.dart';
import '../../compress/models/selected_image.dart';
import '../../tools/models/tool_definition.dart';

class WorkspaceController extends ChangeNotifier {
  final _uuid = const Uuid();

  List<WorkspaceImage> _images = [];
  int _currentIndex = 0;
  ToolDefinition? _activeTool;

  List<WorkspaceImage> get images => _images;
  int get currentIndex => _currentIndex;
  ToolDefinition? get activeTool => _activeTool;

  List<WorkspaceImage> get selectedImages =>
      _images.where((i) => i.isSelected).toList();
  int get selectedCount => selectedImages.length;
  bool get isAllSelected =>
      _images.isNotEmpty && _images.every((i) => i.isSelected);

  void toggleImageSelection(String id) {
    final index = _images.indexWhere((img) => img.id == id);
    if (index == -1) return;
    _images[index] = _images[index].copyWith(
      isSelected: !_images[index].isSelected,
    );
    notifyListeners();
  }

  void selectAllImages() {
    _images = _images.map((img) => img.copyWith(isSelected: true)).toList();
    notifyListeners();
  }

  void clearSelection() {
    _images = _images.map((img) => img.copyWith(isSelected: false)).toList();
    notifyListeners();
  }

  WorkspaceImage? get currentImage {
    if (_images.isEmpty ||
        _currentIndex < 0 ||
        _currentIndex >= _images.length) {
      return null;
    }
    return _images[_currentIndex];
  }

  void initializeWithImages(
    List<SelectedImage> selectedImages, {
    ToolDefinition? initialTool,
  }) {
    _images = selectedImages
        .map((img) => WorkspaceImage(id: _uuid.v4(), sourceImage: img))
        .toList();
    _currentIndex = 0;
    _activeTool = initialTool;
    notifyListeners();
  }

  void addImages(List<SelectedImage> newImages) {
    final newWorkspaceImages = newImages
        .map((img) => WorkspaceImage(id: _uuid.v4(), sourceImage: img))
        .toList();

    _images.addAll(newWorkspaceImages);
    notifyListeners();
  }

  void removeCurrentImage() {
    if (_images.isEmpty) return;

    final target = currentImage;
    if (target != null) {
      for (final step in target.historyStack) {
        SessionFileManager.instance.deleteFile(step.outputPath);
      }
    }

    _images.removeAt(_currentIndex);

    if (_currentIndex >= _images.length) {
      _currentIndex = _images.length - 1;
    }
    notifyListeners();
  }

  void setCurrentIndex(int index) {
    if (index >= 0 && index < _images.length && _currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  void setActiveTool(ToolDefinition? tool) {
    if (_activeTool != tool) {
      _activeTool = tool;
      notifyListeners();
    }
  }

  void updateImageState(
    String id, {
    ProcessingState? processingState,
    String? currentPath,
    String? errorMessage,
    int? currentSizeBytes,
    bool clearResult = false,
  }) {
    final index = _images.indexWhere((img) => img.id == id);
    if (index == -1) return;

    _images[index] = _images[index].copyWith(
      processingState: processingState,
      currentPath: currentPath,
      errorMessage: errorMessage,
      currentSizeBytes: currentSizeBytes,
      clearResult: clearResult,
    );
    notifyListeners();
  }

  /// Pushes a new pipeline operation step onto the image's history stack.
  void pushPipelineStep(String id, PipelineStep step) {
    final index = _images.indexWhere((img) => img.id == id);
    if (index == -1) return;

    SessionFileManager.instance.trackFile(step.outputPath);

    final currentImg = _images[index];
    final updatedStack = List<PipelineStep>.from(currentImg.historyStack)
      ..add(step);

    _images[index] = currentImg.copyWith(
      currentPath: step.outputPath,
      currentSizeBytes: step.sizeBytes,
      processingState: ProcessingState.success,
      errorMessage: null,
      historyStack: updatedStack,
    );

    notifyListeners();
  }

  /// Undoes the last operation from the pipeline history stack.
  void undoLastOperation(String id) {
    final index = _images.indexWhere((img) => img.id == id);
    if (index == -1) return;

    final currentImg = _images[index];
    if (currentImg.historyStack.isEmpty) return;

    final updatedStack = List<PipelineStep>.from(currentImg.historyStack);
    final poppedStep = updatedStack.removeLast();

    SessionFileManager.instance.deleteFile(poppedStep.outputPath);

    if (updatedStack.isEmpty) {
      _images[index] = currentImg.copyWith(
        clearResult: true,
        processingState: ProcessingState.idle,
        errorMessage: null,
        historyStack: const [],
      );
    } else {
      final previousStep = updatedStack.last;
      _images[index] = currentImg.copyWith(
        currentPath: previousStep.outputPath,
        currentSizeBytes: previousStep.sizeBytes,
        processingState: ProcessingState.success,
        errorMessage: null,
        historyStack: updatedStack,
      );
    }

    notifyListeners();
  }

  /// Resets all pipeline operations for the image back to original source.
  void resetImageOperations(String id) {
    final index = _images.indexWhere((img) => img.id == id);
    if (index == -1) return;

    final currentImg = _images[index];
    for (final step in currentImg.historyStack) {
      SessionFileManager.instance.deleteFile(step.outputPath);
    }

    _images[index] = currentImg.copyWith(
      clearResult: true,
      processingState: ProcessingState.idle,
      errorMessage: null,
      historyStack: const [],
    );

    notifyListeners();
  }

  void revertCurrentImage() {
    final current = currentImage;
    if (current == null) return;
    resetImageOperations(current.id);
  }

  void clearWorkspace() {
    SessionFileManager.instance.cleanAllSessionFiles();
    _images.clear();
    _currentIndex = 0;
    _activeTool = null;
    notifyListeners();
  }

  @override
  void dispose() {
    SessionFileManager.instance.cleanAllSessionFiles();
    super.dispose();
  }
}

import '../../compress/models/selected_image.dart';
import 'pipeline_step.dart';

enum ProcessingState { idle, processing, success, error }

class WorkspaceImage {
  final String id;
  final SelectedImage sourceImage;
  final String? currentPath;
  final ProcessingState processingState;
  final String? errorMessage;
  final int? currentSizeBytes;
  final List<PipelineStep> historyStack;
  final bool isSelected;

  const WorkspaceImage({
    required this.id,
    required this.sourceImage,
    this.currentPath,
    this.processingState = ProcessingState.idle,
    this.errorMessage,
    this.currentSizeBytes,
    this.historyStack = const [],
    this.isSelected = true,
  });

  /// The path to display in the viewer.
  /// Shows the latest pipeline output if available, otherwise original source.
  String get displayPath => currentPath ?? sourceImage.path;

  /// The size to display.
  int get displaySizeBytes => currentSizeBytes ?? sourceImage.sizeBytes;

  bool get hasProcessedResult =>
      currentPath != null && processingState == ProcessingState.success;

  bool get canUndo => historyStack.isNotEmpty;
  int get stepCount => historyStack.length;
  String get summaryLabel => historyStack.map((s) => s.label).join(' · ');

  WorkspaceImage copyWith({
    String? id,
    SelectedImage? sourceImage,
    String? currentPath,
    ProcessingState? processingState,
    String? errorMessage,
    int? currentSizeBytes,
    List<PipelineStep>? historyStack,
    bool? isSelected,
    bool clearResult = false,
  }) {
    return WorkspaceImage(
      id: id ?? this.id,
      sourceImage: sourceImage ?? this.sourceImage,
      currentPath: clearResult ? null : (currentPath ?? this.currentPath),
      processingState: processingState ?? this.processingState,
      errorMessage: errorMessage ?? this.errorMessage,
      currentSizeBytes: clearResult
          ? null
          : (currentSizeBytes ?? this.currentSizeBytes),
      historyStack: clearResult
          ? const []
          : (historyStack ?? this.historyStack),
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

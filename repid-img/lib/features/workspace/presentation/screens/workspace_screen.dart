import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../compress/models/selected_image.dart';
import '../../../tools/models/tool_definition.dart';
import '../../models/workspace_image.dart';
import '../../models/image_operation.dart';
import '../../providers/workspace_controller.dart';
import '../widgets/image_thumbnail_strip.dart';
import '../widgets/image_tool_bar.dart';
import '../widgets/unified_image_viewer.dart';

// Import tool settings panels/sheets
import 'panels/workspace_compress_panel.dart';
import 'panels/workspace_resize_panel.dart';
import 'panels/workspace_bg_removal_panel.dart';
import 'panels/workspace_blur_panel.dart';
import 'panels/workspace_flip_panel.dart';
import 'panels/workspace_rotate_panel.dart';
import 'panels/workspace_crop_panel.dart';
import 'panels/workspace_operation_sheet.dart';
import 'panels/batch_progress_panel.dart';
import 'panels/workspace_batch_result_sheet.dart';
import '../../models/batch_job.dart';
import '../../services/batch_processing_service.dart';
import '../../../monetization/services/admob_service.dart';
import '../widgets/privacy_selection_overlay.dart';
import '../widgets/crop_overlay_widget.dart';
import '../../models/privacy_region.dart';
import '../../models/crop_state.dart';

// Import Image->PDF flow
import '../../../pdf/presentation/screens/image_to_pdf_screen.dart';

import 'package:image_size_getter/image_size_getter.dart' as isg;
import 'package:image_size_getter/file_input.dart' as isg_file;
import 'dart:io';

// Import share/save functions
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/presentation/screens/comparison_screen.dart';

class WorkspaceScreen extends StatefulWidget {
  final List<SelectedImage> initialImages;
  final ToolDefinition? initialTool;

  const WorkspaceScreen({
    super.key,
    required this.initialImages,
    this.initialTool,
  });

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  late final WorkspaceController _controller;
  final ImagePicker _picker = ImagePicker();
  List<PrivacyRegion> _privacyRegions = [];
  String? _activeRegionId;
  bool _isDrawingMode = false;
  bool _isBlurPanelActive = false;
  bool _isCropMode = false;
  Rect _cropNormalizedRect = const Rect.fromLTWH(0.0, 0.0, 1.0, 1.0);
  CropAspectRatio _cropAspectRatio = CropAspectRatio.free;

  @override
  void initState() {
    super.initState();
    _controller = WorkspaceController();
    _controller.initializeWithImages(
      widget.initialImages,
      initialTool: widget.initialTool,
    );
    _controller.addListener(_onStateChanged);
    BatchProcessingService.instance.addListener(_onBatchStateChanged);

    // Defer handling initial tool until after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialTool != null) {
        _handleToolSelected(
          ToolItemData(
            label: widget.initialTool!.title,
            icon: widget.initialTool!.icon,
            operation: _mapToolToOperation(widget.initialTool!.id),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    BatchProcessingService.instance.removeListener(_onBatchStateChanged);
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onBatchStateChanged() {
    if (mounted) {
      setState(() {});
      final job = BatchProcessingService.instance.currentJob;
      if (job != null &&
          (job.status == BatchJobStatus.completed ||
              job.status == BatchJobStatus.partiallyFailed ||
              job.status == BatchJobStatus.failed)) {
        WorkspaceBatchResultSheet.show(
          context,
          job: job,
          controller: _controller,
        );
      }
    }
  }

  void _onStateChanged() {
    setState(() {});
  }

  ImageOperation _mapToolToOperation(String toolId) {
    switch (toolId) {
      case 'image_to_pdf':
      case 'pdf':
        return ImageOperation.pdf;
      case 'privacy_blur':
      case 'blur':
        return ImageOperation.blur;
      case 'background_removal':
      case 'backgroundRemoval':
        return ImageOperation.backgroundRemoval;
      case 'image_flipper':
      case 'flip':
        return ImageOperation.flip;
      case 'rotate':
        return ImageOperation.rotate;
      case 'crop':
        return ImageOperation.crop;
      case 'resize':
        return ImageOperation.resize;
      case 'compress':
        return ImageOperation.compress;
      default:
        return ImageOperation.compress;
    }
  }

  void _handleToolSelected(ToolItemData tool) {
    _controller.setActiveTool(
      ToolDefinition(
        id: tool.operation.name,
        title: tool.label,
        subtitle: '',
        icon: tool.icon,
        category: ToolCategory.edit,
        route: '',
        status: ToolStatus.available,
      ),
    );

    switch (tool.operation) {
      case ImageOperation.compress:
      case ImageOperation.convert:
        _showCompressPanel();
        break;
      case ImageOperation.resize:
        _showResizePanel();
        break;
      case ImageOperation.pdf:
        _openPdfFlow();
        break;
      case ImageOperation.backgroundRemoval:
        _showBgRemovalPanel();
        break;
      case ImageOperation.blur:
        _showBlurPanel();
        break;
      case ImageOperation.flip:
        _showFlipPanel();
        break;
      case ImageOperation.rotate:
        _showRotatePanel();
        break;
      case ImageOperation.crop:
        _startCropMode();
        break;
    }
  }

  void _checkGeometricPrivacySafety() {
    if (_privacyRegions.isNotEmpty) {
      setState(() {
        _privacyRegions = [];
        _activeRegionId = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Privacy regions reset due to image transformation.'),
        ),
      );
    }
  }

  Future<bool> _onWillPop() async {
    final hasUnsavedEdits = _controller.images.any((img) => img.canUndo);
    if (!hasUnsavedEdits) return true;

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard Unsaved Changes?'),
        content: const Text(
          'You have unsaved edits in your workspace. Discarding will revert to original files.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    return shouldDiscard ?? false;
  }

  void _showFlipPanel() {
    _checkGeometricPrivacySafety();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WorkspaceFlipPanel(controller: _controller),
    );
  }

  void _showRotatePanel() {
    _checkGeometricPrivacySafety();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WorkspaceRotatePanel(controller: _controller),
    );
  }

  void _startCropMode() {
    _checkGeometricPrivacySafety();
    setState(() {
      _isCropMode = true;
      _cropNormalizedRect = const Rect.fromLTWH(0.0, 0.0, 1.0, 1.0);
      _cropAspectRatio = CropAspectRatio.free;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WorkspaceCropPanel(
        controller: _controller,
        cropNormalizedRect: _cropNormalizedRect,
        activeAspectRatio: _cropAspectRatio,
        onAspectRatioChanged: (ratio) {
          setState(() {
            _cropAspectRatio = ratio;
          });
        },
        onCropRectChanged: (rect) {
          setState(() {
            _cropNormalizedRect = rect;
          });
        },
        onCancel: () {
          Navigator.pop(ctx);
        },
      ),
    ).then((_) {
      if (mounted) {
        setState(() {
          _isCropMode = false;
        });
      }
    });
  }

  void _showBlurPanel() {
    setState(() => _isBlurPanelActive = true);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WorkspaceBlurPanel(
        controller: _controller,
        privacyRegions: _privacyRegions,
        activeRegionId: _activeRegionId,
        isDrawingMode: _isDrawingMode,
        onRegionsChanged: (regions) {
          setState(() {
            _privacyRegions = regions;
          });
        },
        onActiveRegionSelected: (id) {
          setState(() {
            _activeRegionId = id;
          });
        },
        onDrawingModeChanged: (isDrawing) {
          setState(() {
            _isDrawingMode = isDrawing;
          });
        },
      ),
    ).then((_) {
      if (mounted) {
        setState(() {
          _isBlurPanelActive = false;
        });
      }
    });
  }

  void _showBgRemovalPanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WorkspaceBgRemovalPanel(controller: _controller),
    );
  }

  void _showCompressPanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WorkspaceCompressPanel(controller: _controller),
    );
  }

  void _showResizePanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WorkspaceResizePanel(controller: _controller),
    );
  }

  void _openPdfFlow() {
    // Navigate to ImageToPdfScreen with current images
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ImageToPdfScreen()),
    );
  }

  Future<void> _addMoreImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        final List<SelectedImage> selected = [];
        for (var file in images) {
          final sizeBytes = await file.length();
          final fileInput = isg_file.FileInput(File(file.path));
          final size = isg.ImageSizeGetter.getSize(fileInput);
          selected.add(
            SelectedImage(
              path: file.path,
              name: file.name,
              sizeBytes: sizeBytes,
              width: size.width,
              height: size.height,
            ),
          );
        }
        _controller.addImages(selected);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error selecting images: $e')));
      }
    }
  }

  void _openComparisonScreen() {
    final current = _controller.currentImage;
    if (current == null ||
        !current.hasProcessedResult ||
        current.currentPath == null)
      return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ComparisonScreen(
          originalFile: File(current.sourceImage.path),
          processedFile: File(current.currentPath!),
          title: current.sourceImage.name,
          originalBytes: current.sourceImage.sizeBytes,
          processedBytes:
              current.currentSizeBytes ?? current.sourceImage.sizeBytes,
          onSave: () => _saveCurrentImage(),
          onShare: () => _shareCurrentImage(),
        ),
      ),
    );
  }

  Future<void> _saveCurrentImage() async {
    final current = _controller.currentImage;
    if (current == null || current.currentPath == null) return;

    try {
      final hasAccess = await Gal.requestAccess();
      if (hasAccess) {
        await Gal.putImage(current.currentPath!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved to gallery successfully!')),
          );
          AdMobService.instance.showInterstitialIfEligible();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Storage permission denied.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save image: $e')));
      }
    }
  }

  void _shareCurrentImage() {
    final current = _controller.currentImage;
    if (current == null || current.currentPath == null) return;
    SharePlus.instance.share(
      ShareParams(
        files: [XFile(current.currentPath!)],
        text: 'Processed with RepidImg',
      ),
    );
  }

  Widget _buildOperationSummaryChip(WorkspaceImage currentImage, bool isDark) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) => WorkspaceOperationSheet(
            controller: _controller,
            image: currentImage,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.surfaceElevatedDark
              : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.edit_note, size: 14, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(
              currentImage.summaryLabel,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 14,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentImage = _controller.currentImage;
    final hasProcessedResult = currentImage?.hasProcessedResult ?? false;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasUnsavedEdits = _controller.images.any((img) => img.canUndo);

    return PopScope(
      canPop: !hasUnsavedEdits,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppAppBar(
          title: 'Workspace',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              final shouldPop = await _onWillPop();
              if (shouldPop && context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            if (currentImage != null && currentImage.canUndo)
              IconButton(
                icon: const Icon(Icons.undo),
                tooltip: 'Undo Last Operation',
                onPressed: () => _controller.undoLastOperation(currentImage.id),
              ),
            if (hasProcessedResult) ...[
              IconButton(
                icon: const Icon(Icons.restart_alt),
                tooltip: 'Reset All Operations',
                onPressed: _controller.revertCurrentImage,
              ),
              IconButton(
                icon: const Icon(Icons.compare),
                tooltip: 'Compare',
                onPressed: _openComparisonScreen,
              ),
              IconButton(
                icon: const Icon(Icons.save_alt),
                tooltip: 'Save',
                onPressed: _saveCurrentImage,
              ),
              IconButton(
                icon: const Icon(Icons.share),
                tooltip: 'Share',
                onPressed: _shareCurrentImage,
              ),
            ],
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (_controller.images.length > 1)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Selected: ${_controller.selectedCount} / ${_controller.images.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      TextButton(
                        onPressed: _controller.isAllSelected
                            ? _controller.clearSelection
                            : _controller.selectAllImages,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          _controller.isAllSelected ? 'Clear' : 'Select All',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (currentImage != null && currentImage.canUndo)
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 2),
                  child: Center(
                    child: _buildOperationSummaryChip(currentImage, isDark),
                  ),
                ),
              if (BatchProcessingService.instance.isProcessing &&
                  BatchProcessingService.instance.currentJob != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: BatchProgressPanel(
                    job: BatchProcessingService.instance.currentJob!,
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    PageView.builder(
                      itemCount: _controller.images.length,
                      onPageChanged: _controller.setCurrentIndex,
                      controller: PageController(
                        initialPage: _controller.currentIndex,
                      ),
                      itemBuilder: (context, index) {
                        return UnifiedImageViewer(
                          image: _controller.images[index],
                        );
                      },
                    ),
                    if (currentImage != null &&
                        (_privacyRegions.isNotEmpty || _isBlurPanelActive))
                      Positioned.fill(
                        child: PrivacySelectionOverlay(
                          imageWidth: currentImage.sourceImage.width.toDouble(),
                          imageHeight: currentImage.sourceImage.height
                              .toDouble(),
                          regions: _privacyRegions,
                          activeRegionId: _activeRegionId,
                          isDrawingMode: _isDrawingMode,
                          onRegionsChanged: (updated) {
                            setState(() {
                              _privacyRegions = updated;
                            });
                          },
                          onActiveRegionSelected: (id) {
                            setState(() {
                              _activeRegionId = id;
                            });
                          },
                        ),
                      ),
                    if (currentImage != null && _isCropMode)
                      Positioned.fill(
                        child: CropOverlayWidget(
                          imageWidth: currentImage.sourceImage.width.toDouble(),
                          imageHeight: currentImage.sourceImage.height
                              .toDouble(),
                          normalizedRect: _cropNormalizedRect,
                          aspectRatio: _cropAspectRatio,
                          onRectChanged: (updated) {
                            setState(() {
                              _cropNormalizedRect = updated;
                            });
                          },
                        ),
                      ),
                  ],
                ),
              ),
              if (_controller.images.isNotEmpty)
                ImageThumbnailStrip(
                  images: _controller.images,
                  currentIndex: _controller.currentIndex,
                  onImageSelected: _controller.setCurrentIndex,
                  onAddMore: _addMoreImages,
                  onRemoveCurrent: _controller.removeCurrentImage,
                ),
              const SizedBox(height: 12),
              ImageToolBar(
                activeOperation: _controller.activeTool != null
                    ? _mapToolToOperation(_controller.activeTool!.id)
                    : null,
                onToolSelected: _handleToolSelected,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

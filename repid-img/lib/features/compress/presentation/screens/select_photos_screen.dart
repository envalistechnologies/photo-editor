import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/models/workflow_mode.dart';
import '../../../settings/providers/settings_controller.dart';
import '../../../compress/models/selected_image.dart';
import 'package:image_size_getter/image_size_getter.dart' as isg;
import 'package:image_size_getter/file_input.dart' as isg_file;

import '../../../workspace/presentation/screens/workspace_screen.dart';
import '../../../tools/models/tool_definition.dart';
import '../../../tools/data/tool_registry.dart';

class SelectPhotosScreen extends StatefulWidget {
  final WorkflowMode mode;
  final ToolDefinition? initialTool;
  final SettingsController settingsController;

  const SelectPhotosScreen({
    super.key,
    this.mode = WorkflowMode.compress,
    this.initialTool,
    required this.settingsController,
  });

  @override
  State<SelectPhotosScreen> createState() => _SelectPhotosScreenState();
}

class _SelectPhotosScreenState extends State<SelectPhotosScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<SelectedImage> _selectedImages = [];
  bool _isLoading = false;

  Future<void> _pickImages() async {
    setState(() => _isLoading = true);
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        int duplicatesSkipped = 0;
        for (var file in images) {
          // Prevent duplicates by path
          if (_selectedImages.any((img) => img.path == file.path)) {
            duplicatesSkipped++;
            continue;
          }

          final length = await file.length();
          final fileInput = isg_file.FileInput(File(file.path));
          final size = isg.ImageSizeGetter.getSize(fileInput);

          final image = SelectedImage(
            path: file.path,
            name: file.name,
            sizeBytes: length,
            width: size.width,
            height: size.height,
          );
          _selectedImages.add(image);
        }

        if (duplicatesSkipped > 0 && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Skipped $duplicatesSkipped duplicate image(s).'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to pick images: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _clearAll() {
    setState(() {
      _selectedImages.clear();
    });
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  String get _totalSizeFormatted {
    int totalBytes = _selectedImages.fold(0, (sum, img) => sum + img.sizeBytes);
    if (totalBytes < 1024) {
      return '$totalBytes B';
    }
    if (totalBytes < 1024 * 1024) {
      return '${(totalBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(totalBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void _goToSettings() {
    ToolDefinition? initialTool = widget.initialTool;
    if (initialTool == null) {
      if (widget.mode == WorkflowMode.compress) {
        initialTool = ToolRegistry.tools.firstWhere(
          (t) => t.id == 'compress',
          orElse: () => const ToolDefinition(
            id: 'compress',
            title: 'Compress',
            subtitle: '',
            icon: Icons.compress,
            category: ToolCategory.edit,
            route: '',
            status: ToolStatus.available,
          ),
        );
      } else if (widget.mode == WorkflowMode.resize) {
        initialTool = ToolRegistry.tools.firstWhere(
          (t) => t.id == 'resize',
          orElse: () => const ToolDefinition(
            id: 'resize',
            title: 'Resize',
            subtitle: '',
            icon: Icons.aspect_ratio,
            category: ToolCategory.edit,
            route: '',
            status: ToolStatus.available,
          ),
        );
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkspaceScreen(
          initialImages: _selectedImages,
          initialTool: initialTool,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppAppBar(
        title: 'Select Photos',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_selectedImages.isNotEmpty)
            TextButton(
              onPressed: _clearAll,
              child: Text(
                'Clear All',
                style: AppTypography.buttonText.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_selectedImages.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s20,
                  vertical: AppSpacing.s12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_selectedImages.length} photos selected',
                      style: AppTypography.bodyMedium,
                    ),
                    Text(
                      'Total: $_totalSizeFormatted',
                      style: AppTypography.bodyMedium.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(AppSpacing.s20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: AppSpacing.s12,
                    mainAxisSpacing: AppSpacing.s12,
                  ),
                  itemCount: _selectedImages.length + 1,
                  itemBuilder: (context, index) {
                    if (index == _selectedImages.length) {
                      return _buildAddMoreButton(isDark);
                    }
                    return _buildImageThumbnail(
                      _selectedImages[index],
                      index,
                      isDark,
                    );
                  },
                ),
              ),
              if (_selectedImages.length > 50)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s20,
                    vertical: AppSpacing.s8,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.warning,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "That's a lot of photos! Processing in smaller batches (e.g. 20-30) might be more reliable.",
                          style: AppTypography.caption.copyWith(
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s20),
                child: AppButton(
                  text: widget.mode == WorkflowMode.compress
                      ? 'Compress ${_selectedImages.length} Photos'
                      : 'Resize ${_selectedImages.length} Photos',
                  onPressed: _goToSettings,
                  variant: AppButtonVariant.primary,
                ),
              ),
            ] else
              Expanded(
                child: AppEmptyState(
                  icon: Icons.add_photo_alternate_outlined,
                  title: 'No photos selected',
                  description:
                      'Choose one or more photos to start ${widget.mode == WorkflowMode.compress ? 'compressing' : 'resizing'}.\nYour photos are processed locally on your device.',
                  actionText: _isLoading ? 'Loading...' : 'Choose Photos',
                  onActionPressed: _isLoading ? null : _pickImages,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageThumbnail(SelectedImage image, int index, bool isDark) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: AppRadius.medium,
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: AppRadius.medium,
            child: Image.file(
              File(image.path),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(Icons.broken_image, color: AppColors.error),
                );
              },
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => _removeImage(index),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 16, color: Colors.white),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16.0),
                bottomRight: Radius.circular(16.0),
              ),
            ),
            child: Text(
              image.formattedSize,
              style: AppTypography.caption.copyWith(
                color: Colors.white,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddMoreButton(bool isDark) {
    return GestureDetector(
      onTap: _pickImages,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppRadius.medium,
          border: Border.all(
            color: AppColors.primary,
            width: 1.5,
            style: BorderStyle.solid,
          ),
          color: isDark
              ? AppColors.surfaceElevatedDark
              : AppColors.primaryLight.withValues(alpha: 0.3),
        ),
        child: const Center(
          child: Icon(Icons.add, color: AppColors.primary, size: 32),
        ),
      ),
    );
  }
}

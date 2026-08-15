import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_size_getter/image_size_getter.dart' as isg;
import 'package:image_size_getter/file_input.dart' as isg_file;

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../compress/models/selected_image.dart';
import 'operation_picker_sheet.dart';

class AddImagesBottomSheet extends StatefulWidget {
  const AddImagesBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AddImagesBottomSheet(),
    );
  }

  @override
  State<AddImagesBottomSheet> createState() => _AddImagesBottomSheetState();
}

class _AddImagesBottomSheetState extends State<AddImagesBottomSheet> {
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  Future<void> _pickFromGallery() async {
    setState(() => _isLoading = true);
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty && mounted) {
        final selected = await _processXFiles(images);
        if (mounted && selected.isNotEmpty) {
          Navigator.pop(context); // Close AddImagesBottomSheet
          OperationPickerSheet.show(context, selected);
        }
      }
    } catch (e) {
      _showError('Failed to pick images: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickFromCamera() async {
    setState(() => _isLoading = true);
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null && mounted) {
        final selected = await _processXFiles([image]);
        if (mounted && selected.isNotEmpty) {
          Navigator.pop(context); // Close AddImagesBottomSheet
          OperationPickerSheet.show(context, selected);
        }
      }
    } catch (e) {
      _showError('Failed to capture photo: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<List<SelectedImage>> _processXFiles(List<XFile> files) async {
    final List<SelectedImage> result = [];
    for (var file in files) {
      try {
        final length = await file.length();
        final fileInput = isg_file.FileInput(File(file.path));
        final size = isg.ImageSizeGetter.getSize(fileInput);
        result.add(
          SelectedImage(
            path: file.path,
            name: file.name,
            sizeBytes: length,
            width: size.width,
            height: size.height,
          ),
        );
      } catch (_) {
        // Fallback default size if getter fails
        final length = await file.length();
        result.add(
          SelectedImage(
            path: file.path,
            name: file.name,
            sizeBytes: length,
            width: 1080,
            height: 1080,
          ),
        );
      }
    }
    return result;
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s12,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.s16,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Header & Subtitle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Add Images',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          Text(
            'Choose where you want to add images from',
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 16),

          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else ...[
            // Gallery Option
            _buildSourceTile(
              title: 'Gallery',
              subtitle: 'Choose images from your gallery',
              icon: Icons.photo_library_outlined,
              onTap: _pickFromGallery,
              isDark: isDark,
            ),
            const SizedBox(height: 8),

            // Camera Option
            _buildSourceTile(
              title: 'Camera',
              subtitle: 'Take a new photo',
              icon: Icons.camera_alt_outlined,
              onTap: _pickFromCamera,
              isDark: isDark,
            ),
            const SizedBox(height: 8),

            // Files Option
            _buildSourceTile(
              title: 'Files',
              subtitle: 'Browse images on your device',
              icon: Icons.folder_open_outlined,
              onTap: _pickFromGallery, // Browse images
              isDark: isDark,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSourceTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.grey.shade100,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

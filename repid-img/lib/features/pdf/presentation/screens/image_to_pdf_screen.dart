import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_size_getter/image_size_getter.dart' as isg;
import 'package:image_size_getter/file_input.dart' as isg_file;

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../compress/models/selected_image.dart';
import '../../models/pdf_settings.dart';
import '../../services/pdf_generator_service.dart';
import 'pdf_result_screen.dart';
import 'pdf_settings_bottom_sheet.dart';

class ImageToPdfScreen extends StatefulWidget {
  const ImageToPdfScreen({super.key});

  @override
  State<ImageToPdfScreen> createState() => _ImageToPdfScreenState();
}

class _ImageToPdfScreenState extends State<ImageToPdfScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<SelectedImage> _selectedImages = [];
  final PdfGeneratorService _pdfGeneratorService = PdfGeneratorService();

  bool _isLoading = false;
  bool _isGenerating = false;
  String _generationProgressText = '';
  double _generationProgress = 0.0;
  bool _cancelGeneration = false;

  PdfSettings _settings = const PdfSettings();

  Future<void> _pickImages() async {
    setState(() => _isLoading = true);
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        int duplicatesSkipped = 0;
        for (var file in images) {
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

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PdfSettingsBottomSheet(
        initialSettings: _settings,
        onSettingsChanged: (newSettings) {
          setState(() {
            _settings = newSettings;
          });
        },
      ),
    );
  }

  Future<void> _generatePdf() async {
    if (_selectedImages.isEmpty) return;

    setState(() {
      _isGenerating = true;
      _cancelGeneration = false;
      _generationProgress = 0.0;
      _generationProgressText = 'Preparing...';
    });

    try {
      final result = await _pdfGeneratorService.generatePdf(
        images: _selectedImages,
        settings: _settings,
        isCancelled: () => _cancelGeneration,
        onProgress: (progress, currentFile) {
          if (mounted) {
            setState(() {
              _generationProgress = progress;
              _generationProgressText = 'Processing: $currentFile';
            });
          }
        },
      );

      if (mounted && !_cancelGeneration) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => PdfResultScreen(result: result)),
        );
      }
    } catch (e) {
      if (mounted && !_cancelGeneration) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to generate PDF: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primary;
    final backgroundColor = isDark
        ? AppColors.backgroundDark
        : AppColors.backgroundLight;
    final surfaceColor = isDark
        ? AppColors.surfaceDark
        : AppColors.surfaceLight;
    final textColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppAppBar(
        title: 'Image to PDF',
        actions: [
          if (_selectedImages.isNotEmpty && !_isGenerating)
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: _showSettings,
              tooltip: 'PDF Settings',
            ),
        ],
      ),
      body: _selectedImages.isEmpty
          ? _buildEmptyState()
          : _buildWorkspace(isDark, surfaceColor, textColor),
      bottomNavigationBar: _selectedImages.isEmpty
          ? null
          : _buildBottomBar(primaryColor),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: _isLoading
          ? const CircularProgressIndicator()
          : AppEmptyState(
              icon: Icons.picture_as_pdf_outlined,
              title: 'Image to PDF',
              description: 'Turn your photos into a single PDF document.',
              actionText: 'Add Photos',
              onActionPressed: _pickImages,
            ),
    );
  }

  Widget _buildWorkspace(bool isDark, Color surfaceColor, Color textColor) {
    if (_isGenerating) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.s24),
              Text(
                'Creating PDF',
                style: AppTypography.heading.copyWith(color: textColor),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                _generationProgressText,
                style: AppTypography.body.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s16),
              LinearProgressIndicator(value: _generationProgress),
              const SizedBox(height: AppSpacing.s32),
              TextButton(
                onPressed: () {
                  setState(() {
                    _cancelGeneration = true;
                  });
                },
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_selectedImages.length} images selected',
                style: AppTypography.bodyMedium.copyWith(color: textColor),
              ),
              TextButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Add More'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.all(AppSpacing.s16),
            itemCount: _selectedImages.length,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (oldIndex < newIndex) {
                  newIndex -= 1;
                }
                final item = _selectedImages.removeAt(oldIndex);
                _selectedImages.insert(newIndex, item);
              });
            },
            itemBuilder: (context, index) {
              final image = _selectedImages[index];
              return Card(
                key: ValueKey(image.path),
                margin: const EdgeInsets.only(bottom: AppSpacing.s8),
                color: surfaceColor,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s4,
                  ),
                  leading: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: AppRadius.small,
                        child: Image.file(
                          File(image.path),
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          cacheWidth:
                              180, // efficient memory decoding for thumbnails
                        ),
                      ),
                      Positioned(
                        top: 2,
                        left: 2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  title: Text(
                    image.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium.copyWith(color: textColor),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: AppColors.error,
                        ),
                        onPressed: () => _removeImage(index),
                      ),
                      const Icon(Icons.drag_handle, color: Colors.grey),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(Color primaryColor) {
    if (_isGenerating) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.surfaceElevatedDark
            : AppColors.surfaceElevatedLight,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: AppButton(text: 'Generate PDF', onPressed: _generatePdf),
      ),
    );
  }
}

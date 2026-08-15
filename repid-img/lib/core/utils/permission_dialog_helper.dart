import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class PermissionDialogHelper {
  /// Displays a contextual pre-request explanation before opening the photo picker.
  static Future<bool> showPhotoAccessExplanation(BuildContext context) async {
    final bool? proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.photo_library_outlined, color: AppColors.primary),
            SizedBox(width: 8),
            Text(
              'Select Photos',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const Text(
          'RapidImg uses your system photo picker to select images for editing and compression.',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    return proceed ?? false;
  }
}

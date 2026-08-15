import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_app_bar.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
      height: 1.6,
    );
    final bodyStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.normal,
      color: isDark
          ? AppColors.textSecondaryDark
          : AppColors.textSecondaryLight,
      height: 1.7,
    );
    final boldBody = bodyStyle.copyWith(
      fontWeight: FontWeight.w600,
      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
    );

    return Scaffold(
      appBar: AppAppBar(
        title: 'Privacy Policy',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s20),
        children: [
          Text(
            'Last updated: August 2026',
            style: bodyStyle.copyWith(
              fontStyle: FontStyle.italic,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),

          Text(
            'RepidImg ("the App") is committed to protecting your privacy. This Privacy Policy explains how the App handles your data when you use our image processing services.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s20),

          // 1
          Text('1. Data Collection', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'RepidImg does NOT collect, transmit, or store any personal data on external servers. '
            'The App operates entirely on your device. We do not require account creation, login, '
            'email addresses, phone numbers, or any personally identifiable information to use the App.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 2
          Text('2. Image & File Access', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'The App requests access to your device\'s photo gallery and file storage solely for the purpose of:',
            style: bodyStyle,
          ),
          const SizedBox(height: 4),
          _buildBullet(
            'Reading images you select for compression, resizing, conversion, or PDF generation.',
            bodyStyle,
          ),
          _buildBullet(
            'Saving processed output files to your device storage.',
            bodyStyle,
          ),
          _buildBullet(
            'Generating temporary files during image processing, which are stored in the app\'s cache directory.',
            bodyStyle,
          ),
          const SizedBox(height: 6),
          Text(
            'Your original images are never modified, overwritten, or deleted by the App unless you explicitly choose to do so. '
            'All image processing happens locally on your device.',
            style: boldBody,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 3
          Text('3. No Cloud Upload', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'RepidImg does NOT upload your images, documents, or any file content to any cloud service, '
            'remote server, or third-party API. All compression, resizing, format conversion, and PDF '
            'generation processes are performed entirely on your device using local processing libraries.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 4
          Text('4. No Analytics or Tracking', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'The App does not integrate any analytics SDKs, crash reporting tools, advertising networks, '
            'or tracking technologies. We do not track your usage patterns, browsing behavior, location, '
            'device identifiers, or any other telemetry data.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 5
          Text('5. Local Storage', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'The App stores the following data locally on your device:',
            style: bodyStyle,
          ),
          const SizedBox(height: 4),
          _buildBullet(
            'App Preferences: Theme selection, default compression settings, resize presets, and output format preferences. Stored using SharedPreferences.',
            bodyStyle,
          ),
          _buildBullet(
            'Processing History: A local record of your image processing sessions (file sizes, operation type, timestamps). Stored in a local SQLite database. This data never leaves your device.',
            bodyStyle,
          ),
          _buildBullet(
            'Temporary Files: Processed images and PDFs are stored in your device\'s temporary/cache directory until you save them permanently or the system clears the cache.',
            bodyStyle,
          ),
          const SizedBox(height: 6),
          Text(
            'You can clear your processing history and reset all preferences at any time from the Settings screen.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 6
          Text('6. Third-Party Services', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'The App does not use any third-party services that collect user data. The sharing functionality '
            'uses your device\'s built-in sharing mechanism (Android Share Sheet), which is controlled by '
            'your operating system and the apps you choose to share with.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 7
          Text('7. Children\'s Privacy', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'The App does not knowingly collect any personal information from children under the age of 13. '
            'Since the App does not collect any personal data from any user, it is safe for use by individuals of all ages.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 8
          Text('8. Permissions', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'The App requests the following device permissions:',
            style: bodyStyle,
          ),
          const SizedBox(height: 4),
          _buildBullet(
            'Storage / Photos Access: Required to read images you select and save processed results.',
            bodyStyle,
          ),
          _buildBullet(
            'Camera (optional): If you choose to capture a photo directly within the App for processing.',
            bodyStyle,
          ),
          const SizedBox(height: 6),
          Text(
            'These permissions are used exclusively for the stated purposes and can be revoked at any time through your device\'s system settings.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 9
          Text('9. Data Security', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'Since all data remains on your device, the security of your data is governed by your device\'s '
            'own security measures (screen lock, encryption, etc.). We recommend keeping your device\'s '
            'operating system and security patches up to date.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 10
          Text('10. Changes to This Policy', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'We may update this Privacy Policy from time to time. Any changes will be reflected in the App '
            'with an updated "Last updated" date. We encourage you to review this policy periodically.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 11
          Text('11. Contact Us', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'If you have any questions or concerns about this Privacy Policy, please contact us at:',
            style: bodyStyle,
          ),
          const SizedBox(height: 4),
          Text(
            'envalistechnologies@gmail.com',
            style: boldBody.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.s32),
        ],
      ),
    );
  }

  Widget _buildBullet(String text, TextStyle style) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ', style: style.copyWith(fontWeight: FontWeight.bold)),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}

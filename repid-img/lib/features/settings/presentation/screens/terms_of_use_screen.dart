import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_app_bar.dart';

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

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
        title: 'Terms of Use',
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
            'Please read these Terms of Use ("Terms") carefully before using RepidImg ("the App"). '
            'By downloading, installing, or using the App, you agree to be bound by these Terms.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s20),

          // 1
          Text('1. Acceptance of Terms', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'By accessing or using RepidImg, you acknowledge that you have read, understood, and agree to '
            'be bound by these Terms. If you do not agree to these Terms, you must not use the App.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 2
          Text('2. Description of Service', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'RepidImg is a free, offline image utility application that provides the following services:',
            style: bodyStyle,
          ),
          const SizedBox(height: 4),
          _buildBullet(
            'Image compression (quality-based and target-size)',
            bodyStyle,
          ),
          _buildBullet(
            'Image resizing (custom dimensions, percentage, and presets)',
            bodyStyle,
          ),
          _buildBullet('Image format conversion (JPG, PNG, WebP)', bodyStyle),
          _buildBullet('Image to PDF conversion', bodyStyle),
          _buildBullet('Batch processing of multiple images', bodyStyle),
          _buildBullet('Before/after image comparison', bodyStyle),
          _buildBullet(
            'Local processing history and activity tracking',
            bodyStyle,
          ),
          const SizedBox(height: 6),
          Text(
            'All services are provided entirely on-device. No internet connection is required for core functionality.',
            style: boldBody,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 3
          Text('3. License', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'We grant you a limited, non-exclusive, non-transferable, revocable license to use the App for '
            'personal, non-commercial purposes on any device that you own or control, subject to these Terms.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 4
          Text('4. User Responsibilities', style: headingStyle),
          const SizedBox(height: 6),
          Text('By using the App, you agree to:', style: bodyStyle),
          const SizedBox(height: 4),
          _buildBullet(
            'Use the App only for lawful purposes and in accordance with these Terms.',
            bodyStyle,
          ),
          _buildBullet(
            'Ensure that you have the legal right to process any images you select within the App.',
            bodyStyle,
          ),
          _buildBullet(
            'Not use the App to process, distribute, or share illegal, obscene, defamatory, or infringing content.',
            bodyStyle,
          ),
          _buildBullet(
            'Not attempt to reverse engineer, decompile, disassemble, or otherwise derive the source code of the App.',
            bodyStyle,
          ),
          _buildBullet(
            'Not use the App for any purpose that could harm, disable, or impair the App or interfere with other users.',
            bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 5
          Text('5. Intellectual Property', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'The App, including its design, code, user interface, icons, graphics, and all related intellectual '
            'property, is owned by Envalis Technologies and is protected by applicable copyright, trademark, '
            'and other intellectual property laws. You may not copy, modify, distribute, or create derivative '
            'works based on the App without prior written consent.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 6
          Text('6. Your Content', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'You retain full ownership of all images, documents, and files that you process using the App. '
            'The App does not claim any rights over your content. Processing your images through the App '
            'does not transfer any rights to us or any third party.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 7
          Text('7. No Warranty', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'The App is provided on an "AS IS" and "AS AVAILABLE" basis without warranties of any kind, '
            'either express or implied, including but not limited to implied warranties of merchantability, '
            'fitness for a particular purpose, and non-infringement.',
            style: bodyStyle,
          ),
          const SizedBox(height: 6),
          Text('We do not warrant that:', style: bodyStyle),
          const SizedBox(height: 4),
          _buildBullet(
            'The App will meet your specific requirements.',
            bodyStyle,
          ),
          _buildBullet(
            'The App will be uninterrupted, timely, secure, or error-free.',
            bodyStyle,
          ),
          _buildBullet(
            'The results obtained from the App will be accurate or reliable.',
            bodyStyle,
          ),
          _buildBullet(
            'The quality of any processed images will meet your expectations.',
            bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 8
          Text('8. Limitation of Liability', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'To the maximum extent permitted by applicable law, in no event shall Envalis Technologies, '
            'its developers, officers, directors, employees, or agents be liable for any indirect, incidental, '
            'special, consequential, or punitive damages, including but not limited to:',
            style: bodyStyle,
          ),
          const SizedBox(height: 4),
          _buildBullet('Loss of data, images, or files.', bodyStyle),
          _buildBullet(
            'Loss of profits, revenue, or business opportunities.',
            bodyStyle,
          ),
          _buildBullet('Damage to your device or storage.', bodyStyle),
          _buildBullet(
            'Any other losses arising from the use of or inability to use the App.',
            bodyStyle,
          ),
          const SizedBox(height: 6),
          Text(
            'You acknowledge that you are solely responsible for maintaining backups of your original images '
            'before processing them through the App.',
            style: boldBody,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 9
          Text('9. Image Processing Disclaimer', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'While the App is designed to preserve image quality during compression and resizing, '
            'some loss of quality may occur depending on the settings you choose. The App provides '
            'preview and comparison tools to help you evaluate results before saving. We recommend:',
            style: bodyStyle,
          ),
          const SizedBox(height: 4),
          _buildBullet(
            'Always keeping a backup of your original, unprocessed images.',
            bodyStyle,
          ),
          _buildBullet(
            'Reviewing processed images before sharing or distributing them.',
            bodyStyle,
          ),
          _buildBullet(
            'Using the comparison feature to verify quality before saving.',
            bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 10
          Text('10. Updates and Modifications', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'We reserve the right to modify, update, or discontinue the App at any time without prior notice. '
            'Updates may add, modify, or remove features. Continued use of the App after any modifications '
            'constitutes your acceptance of the updated Terms.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 11
          Text('11. Termination', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'You may stop using the App and uninstall it at any time. We may also terminate or suspend your '
            'access to the App at any time, without notice, for conduct that we believe violates these Terms '
            'or is harmful to other users or third parties.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 12
          Text('12. Governing Law', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'These Terms shall be governed by and construed in accordance with the laws of India, '
            'without regard to its conflict of law provisions. Any disputes arising from these Terms '
            'shall be subject to the exclusive jurisdiction of the courts in India.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 13
          Text('13. Severability', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'If any provision of these Terms is found to be unenforceable or invalid by a court of competent '
            'jurisdiction, that provision shall be limited or eliminated to the minimum extent necessary so '
            'that these Terms shall otherwise remain in full force and effect.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 14
          Text('14. Entire Agreement', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'These Terms, together with the Privacy Policy, constitute the entire agreement between you and '
            'Envalis Technologies regarding the use of the App, superseding any prior agreements.',
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.s16),

          // 15
          Text('15. Contact Information', style: headingStyle),
          const SizedBox(height: 6),
          Text(
            'If you have any questions about these Terms of Use, please contact us at:',
            style: bodyStyle,
          ),
          const SizedBox(height: 4),
          Text(
            'envalistechnologies@gmail.com',
            style: boldBody.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 6),
          Text('Envalis Technologies\nIndia', style: bodyStyle),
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

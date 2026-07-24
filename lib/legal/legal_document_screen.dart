import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'legal_documents.dart';

/// Renders a [LegalDocument] as a clean, readable screen. Shared by the
/// customer and vendor apps so Privacy Policy, Terms of Service and Community
/// Guidelines read identically wherever they're opened.
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(document.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              Text(document.title, style: AppTextStyles.headlineLg()),
              const SizedBox(height: 6),
              Text(
                document.lastUpdated,
                style: AppTextStyles.labelSm(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Text(
                document.intro,
                style: AppTextStyles.bodyLg(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              for (final section in document.sections) ...[
                const SizedBox(height: 20),
                Text(
                  section.heading,
                  style: AppTextStyles.labelMd(color: AppColors.onSurface).copyWith(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  section.body,
                  style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant).copyWith(height: 1.5),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

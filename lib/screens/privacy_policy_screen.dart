import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const List<_PolicySection> _sections = [
    _PolicySection(
      title: '1. Data We Collect',
      paragraphs: [],
      bullets: [
        'Account Information: Your email address and basic profile details you provide when signing up or logging in.',
        'Financial Records: Transactions, amounts, categories, currencies, notes, and dates that you manually enter or import.',
        'Receipt Images (Optional): Photos you choose to scan or upload when using the receipt scanning feature.',
        'Basic Technical Data: Essential session tokens and local preferences (such as theme or display settings) stored on your device to keep you signed in and ensure the app works smoothly.',
      ],
    ),
    _PolicySection(
      title: '2. How We Use Your Data',
      paragraphs: [],
      trailingParagraphs: [
        'We do not sell, rent, or trade your personal data or financial records to advertisers or third-party data brokers.',
      ],
      bullets: [
        'To authenticate your account and sync your records across mobile and web devices.',
        'To display your spending summaries, budgets, and financial insights.',
        'To process receipt scans when you explicitly use that feature.',
        'To maintain app security, diagnose bugs, and prevent unauthorized access.',
      ],
    ),
    _PolicySection(
      title: '3. Data Storage & Security',
      paragraphs: [],
      bullets: [
        'Your account and synced financial data are stored securely using Supabase, which provides encrypted data transmission (HTTPS/TLS) and access controls.',
        'Authentication credentials are handled through secure authentication flows rather than stored as plain text inside the app.',
        'Only authenticated requests tied to your account can access your personal records, enforced through backend security rules.',
      ],
    ),
    _PolicySection(
      title: '4. Third-Party Services',
      paragraphs: [
        'FinWise relies on the following core infrastructure service to function:',
      ],
      trailingParagraphs: [
        'We do not use third-party advertising networks or cross-site tracking cookies.',
      ],
      bullets: [
        'Supabase: Used for user authentication, cloud database storage, and cross-platform data synchronization.',
        'Google Fonts: Used to load the Inter typeface.',
        'Google OAuth: Used when you choose Google sign-in.',
      ],
    ),
    _PolicySection(
      title: '5. AI Processing',
      paragraphs: [],
      bullets: [
        'AI features run on-demand only through our backend API (/api/ai-purchase-insights, /api/scan-receipt, /api/ai-chat) — never directly from the app client.',
        'Depending on the feature you trigger, requests are processed using Google Gemini or OpenAI.',
        'Only the data required for that action is sent: recent transaction summaries (amount, category, merchant, date) with currency, uploaded receipt images, or your chat messages.',
        'AI-generated insights are for reference only — please review amounts and categories before saving or acting on them.',
      ],
    ),
    _PolicySection(
      title: '6. Your Rights & Choices',
      paragraphs: [],
      bullets: [
        'Access & Review: You can view your profile information and recorded transactions directly inside the app on mobile or web.',
        'Edit or Delete Records: You can update or remove individual transactions and expense entries whenever you wish.',
        'Account & Data Removal: If you want your account and associated records permanently removed, you can submit a request through the contact channel below.',
      ],
    ),
    _PolicySection(
      title: '7. Changes to This Policy',
      paragraphs: [
        'We may update this Privacy Policy from time to time as new features are added to FinWise. Any updates will be reflected by the "Last Updated" date at the top of this page.',
      ],
      bullets: [],
    ),
    _PolicySection(
      title: '8. Contact Us',
      paragraphs: [
        'If you have questions, feedback, or data removal requests regarding this Privacy Policy, please reach out through our project team on GitHub (SocketSync/AIO) by opening an issue with the label "privacy".',
      ],
      bullets: [],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final TextTheme textTheme =
        GoogleFonts.interTextTheme(Theme.of(context).textTheme);
    final Color bodyColor =
        isDark ? const Color(0xFFCBD5E1) : AppColors.onSurfaceVariant;
    final Color headingColor =
        isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.pageHorizontalPadding,
            vertical: AppTheme.pageVerticalPadding,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PolicyCard(
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Privacy Policy',
                          style: textTheme.headlineSmall?.copyWith(
                            color: headingColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Last Updated: December 29, 2026',
                          style: textTheme.bodySmall?.copyWith(
                            color: bodyColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Welcome to FinWise. Your privacy matters to us. This Privacy Policy explains what information we collect, how we use it, how we store and protect it, and what choices you have when using our mobile app (Flutter) and web app (HTML).',
                          style: textTheme.bodyMedium?.copyWith(
                            color: bodyColor,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.sectionSpacing),
                  for (final _PolicySection section in _sections) ...[
                    _PolicyCard(
                      isDark: isDark,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section.title,
                            style: textTheme.titleMedium?.copyWith(
                              color: headingColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          for (final String paragraph
                              in section.paragraphs) ...[
                            const SizedBox(height: 10),
                            Text(
                              paragraph,
                              style: textTheme.bodyMedium?.copyWith(
                                color: bodyColor,
                                height: 1.6,
                              ),
                            ),
                          ],
                          if (section.bullets.isNotEmpty) ...[
                            if (section.paragraphs.isNotEmpty)
                              const SizedBox(height: 8),
                            for (final String bullet in section.bullets)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Icon(
                                        Icons.circle,
                                        size: 6,
                                        color: isDark
                                            ? const Color(0xFF93C5FD)
                                            : AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        bullet,
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: bodyColor,
                                          height: 1.6,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                          for (final String paragraph
                              in section.trailingParagraphs) ...[
                            const SizedBox(height: 10),
                            Text(
                              paragraph,
                              style: textTheme.bodyMedium?.copyWith(
                                color: bodyColor,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.sectionSpacing),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.isDark, required this.child});

  final bool isDark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: AppTheme.cardDecoration(
        color:
            isDark ? const Color(0xFF131C31) : AppColors.surfaceContainerLowest,
        borderColor: isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral,
      ),
      child: child,
    );
  }
}

class _PolicySection {
  const _PolicySection({
    required this.title,
    required this.paragraphs,
    required this.bullets,
    this.trailingParagraphs = const [],
  });

  final String title;
  final List<String> paragraphs;
  final List<String> bullets;
  final List<String> trailingParagraphs;
}

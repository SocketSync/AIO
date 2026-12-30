import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/responsive_page_container.dart';

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  static const List<_TermsSection> _sections = [
    _TermsSection(
      title: '1. Acceptance of Terms',
      body:
          'By creating an account or accessing FinWise (mobile or web portal), you agree to these Terms of Use. If you do not agree with any part of these terms, please discontinue use of the application.',
    ),
    _TermsSection(
      title: '2. Educational & Budgeting Scope',
      body:
          'FinWise is a personal finance tracking and budgeting tool developed for educational and productivity purposes. AI-generated insights, cash-flow forecasts, and simulator projections are estimates only and do not constitute licensed financial, tax, or investment advice.',
    ),
    _TermsSection(
      title: '3. Account Registration, Security & Demo Account Policy',
      body:
          'You are responsible for maintaining the confidentiality of your login credentials. The shared public demo account (demo@finwise-app.xyz) is provided strictly for transaction testing; altering or deleting the demo profile is restricted.',
    ),
    _TermsSection(
      title: '4. AI Receipt Scanning & Automated Insights',
      body:
          'Receipt images submitted for OCR parsing are processed securely through server-side API proxies. Extracted line items and AI-generated spending insights may occasionally contain inaccuracies; please review and verify all amounts before saving.',
    ),
    _TermsSection(
      title: '5. User Data, Export & Account Deletion',
      body:
          'You retain ownership of your transaction and goal records. You may export your data as JSON at any time from Profile & Account and permanently delete your profile, transactions, savings goals, and authentication record using the Danger Zone control.',
    ),
    _TermsSection(
      title: '6. Acceptable Use & Service Availability',
      body:
          'You agree not to abuse API endpoints, bypass Row Level Security policies, or upload unlawful content. FinWise is provided on an "as is" basis; third-party AI and cloud services may experience occasional rate limits or downtime.',
    ),
    _TermsSection(
      title: '7. Contact & Effective Date',
      body:
          'Last updated: December 2026. For questions or feedback regarding FinWise, please reach out to the FinWise — All In One Team via the project repository (SocketSync/AIO).',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF131C31) : Colors.white;
    final borderColor = isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral;
    final titleColor = isDark ? const Color(0xFFF1F5F9) : AppColors.primary;
    final bodyColor = isDark ? const Color(0xFFCBD5E1) : AppColors.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Terms of Use',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: isDark ? 0.25 : 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.gavel_rounded,
                            color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FinWise Terms of Use',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: titleColor,
                                ),
                              ),
                              Text(
                                'Last updated: December 2026 • FinWise — All In One Team',
                                style: TextStyle(fontSize: 11.5, color: bodyColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ..._sections.map(
                      (section) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              section.title,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              section.body,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.5,
                                color: bodyColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _TermsSection {
  final String title;
  final String body;

  const _TermsSection({required this.title, required this.body});
}

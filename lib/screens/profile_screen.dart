import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../providers/profile_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/app_update_service.dart';
import '../services/auth_service.dart';
import '../services/profile_export_service.dart';
import '../providers/finwise_extensions_provider.dart';
import '../theme/app_theme.dart';
import '../utils/demo_dataset_helper.dart';
import '../widgets/finwise_top_bar_actions.dart';
import '../widgets/global_feedback.dart';
import '../widgets/notifications_center_sheet.dart';
import '../widgets/profile/enhanced_account_deletion_dialog.dart';
import '../widgets/responsive_page_container.dart';
import '../widgets/theme_reveal_host.dart';

class ProfileScreen extends StatefulWidget {
  final bool isPrimaryTab;
  const ProfileScreen({super.key, this.isPrimaryTab = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  final _phoneController = TextEditingController();
  final _budgetController = TextEditingController();
  final _budgetFocusNode = FocusNode();
  bool _isExporting = false;
  bool _hasUnsavedAvatar = false;
  String? _openSection; // null = all sections collapsed by default

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    _budgetController.dispose();
    _budgetFocusNode.dispose();
    super.dispose();
  }

  void _syncControllers(ProfileProvider profile) {
    _nameController.text = profile.displayName;
    _usernameController.text = profile.username;
    _bioController.text = profile.bio;
    _phoneController.text = profile.phone;
    _budgetController.text = profile.monthlyBudget.toStringAsFixed(2);
  }

  void _toggleSection(String key) {
    setState(() {
      _openSection = _openSection == key ? null : key;
    });
  }

  bool _isDemoUser(AuthService auth) {
    final email = auth.currentUser?.email.toLowerCase().trim() ?? '';
    return email == 'demo@finwise-app.xyz' ||
        auth.currentUser?.id == '00000000-0000-4000-8000-000000000001';
  }

  void _showMessage(String message, {bool isError = false}) {
    AppToast.show(context, message, isError: isError);
  }

  Future<void> _save(ProfileProvider profile, {String? sectionLabel}) async {
    final auth = context.read<AuthService>();
    if (_isDemoUser(auth)) {
      _showDemoRestrictedDialog();
      return;
    }
    if (_formKey.currentState != null && !_formKey.currentState!.validate()) {
      return;
    }
    final success = await profile.save(auth);
    if (!mounted) return;
    if (success) {
      final theme = context.read<ThemeProvider>();
      await theme.setThemeMode(_themeMode(profile.themePreference));
      setState(() {
        _openSection = null; // Auto-collapse all sections on success
        _hasUnsavedAvatar = false;
      });
      _showMessage(sectionLabel != null
          ? '$sectionLabel saved successfully.'
          : 'Profile updated successfully.');
    } else {
      _showMessage(profile.errorMessage ?? 'Failed to update profile.',
          isError: true);
    }
  }

  /// AIO-131: Displays a restriction dialog blocking destructive actions on the demo account.
  void _showDemoRestrictedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.shield_outlined,
            color: AppColors.alertCoral, size: 44),
        title: const Text(
          'Demo Account Restricted',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'Editing or deleting profile details is disabled on the shared Demo account.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }

  Future<void> _export(ProfileProvider profile) async {
    setState(() => _isExporting = true);
    try {
      final auth = context.read<AuthService>();
      final transactions = context.read<TransactionProvider>().transactions;
      final goals = context.read<SavingsGoalProvider>().goals;
      final user = auth.currentUser;
      final exportProfile = UserProfile(
        id: user?.id ?? '',
        email: profile.email,
        displayName: profile.displayName,
        username: profile.username,
        bio: profile.bio,
        avatarUrl: profile.avatarUrl,
        phone: profile.phone,
        occupation: profile.bio,
        currency: profile.currency,
        monthlyBudget: profile.monthlyBudget,
        themePreference: profile.themePreference,
        aiInsightsEnabled: profile.aiInsightsEnabled,
        overspendingAlertsEnabled: profile.overspendingAlertsEnabled,
      );
      final fileName = await ProfileExportService().downloadProfileData(
        profile: exportProfile,
        transactions: transactions,
        savingsGoals: goals,
      );
      if (!mounted) return;
      _showMessage('Downloaded $fileName');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not export profile data.', isError: true);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _handleSignOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out of FinWise?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.alertCoral),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    context.read<TransactionProvider>().clear();
    context.read<SavingsGoalProvider>().clear();
    await context.read<AuthService>().signOut();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }

  Future<void> _deleteAccount() async {
    final auth = context.read<AuthService>();
    if (_isDemoUser(auth)) {
      _showDemoRestrictedDialog();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => EnhancedAccountDeletionDialog(
        expectedEmail: auth.currentUser?.email,
        onExportData: () => Navigator.of(context).pushNamed('/report-preview'),
        onConfirmDelete: () => auth.deleteAccount(),
      ),
    );
    if (confirmed != true || !mounted) return;
    context.read<TransactionProvider>().clear();
    context.read<SavingsGoalProvider>().clear();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }

  ThemeMode _themeMode(String value) {
    if (value == 'light') return ThemeMode.light;
    if (value == 'dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDark(context);
    final privacyIconColor =
        isDark ? const Color(0xFF93C5FD) : AppColors.primary;
    final isDemo = _isDemoUser(auth);
    final txCount = context.watch<TransactionProvider>().transactions.length;
    final goalsCount = context.watch<SavingsGoalProvider>().goals.length;

    ProfileProvider? existingProfileProvider;
    try {
      existingProfileProvider =
          Provider.of<ProfileProvider>(context, listen: false);
    } catch (_) {
      existingProfileProvider = null;
    }

    if (existingProfileProvider != null &&
        !existingProfileProvider.hasLoaded &&
        !existingProfileProvider.isLoading &&
        auth.currentUser != null) {
      final globalProvider = existingProfileProvider;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) globalProvider.load(auth);
      });
    }

    final content = Consumer<ProfileProvider>(
      builder: (context, profile, _) {
        if (!profile.isLoading &&
            _nameController.text.isEmpty &&
            profile.displayName.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _syncControllers(profile);
          });
        } else if (!profile.isLoading &&
            !profile.isDirty &&
            !_budgetFocusNode.hasFocus &&
            _budgetController.text !=
                profile.monthlyBudget.toStringAsFixed(2)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !profile.isDirty && !_budgetFocusNode.hasFocus) {
              _budgetController.text = profile.monthlyBudget.toStringAsFixed(2);
            }
          });
        }

          final initial = profile.displayName.isNotEmpty
              ? profile.displayName.characters.first.toUpperCase()
              : 'U';

          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: const Text(
                'Profile & Account',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                FinWiseTopBarActions(
                  isProfileActive: true,
                  leadingAction: (_hasUnsavedAvatar && !isDemo)
                      ? FilledButton(
                          onPressed: profile.isSaving
                              ? null
                              : () => _save(profile, sectionLabel: 'Profile photo'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: AppColors.onPrimary,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            minimumSize: const Size(0, 32),
                            shape: const StadiumBorder(),
                          ),
                          child: profile.isSaving
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: AppColors.onPrimary),
                                )
                              : const Text('Save Photo',
                                  style: TextStyle(
                                      fontSize: 11.5, fontWeight: FontWeight.w700)),
                        )
                      : null,
                ),
              ],
            ),
            body: profile.isLoading
                ? const Center(child: CircularProgressIndicator())
                : SafeArea(
                    child: ResponsivePageContainer(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Dark-Navy Profile Hero Card with 3-Column Mini Stats
                            _ProfileHeroCard(
                              initial: initial,
                              avatarUrl: profile.avatarUrl,
                              avatarBytes: profile.avatarBytes,
                              displayName: profile.displayName.isNotEmpty
                                  ? profile.displayName
                                  : 'FinWise User',
                              email: profile.email,
                              currency: profile.currency,
                              txCount: txCount,
                              goalsCount: goalsCount,
                              onPickAvatar: () async {
                                if (isDemo) {
                                  _showDemoRestrictedDialog();
                                  return;
                                }
                                final error = await profile.pickAvatar();
                                if (!mounted) return;
                                if (error != null) {
                                  _showMessage(error, isError: true);
                                } else {
                                  setState(() => _hasUnsavedAvatar = true);
                                }
                              },
                            ),

                            if (isDemo) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF451A03)
                                          .withValues(alpha: 0.65)
                                      : const Color(0xFFFFFBEB),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isDark
                                        ? const Color(0xFFB45309)
                                            .withValues(alpha: 0.6)
                                        : const Color(0xFFFDE68A),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      size: 18,
                                      color: isDark
                                          ? const Color(0xFFFDE68A)
                                          : const Color(0xFF92400E),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Demo Mode: Profile editing is read-only, but you can still toggle Dark Mode and reset sample data.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? const Color(0xFFFDE68A)
                                              : const Color(0xFF92400E),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    TextButton.icon(
                                      onPressed: () {
                                        final txP = context.read<TransactionProvider>();
                                        final goalP = context.read<SavingsGoalProvider>();
                                        FinWiseExtensionsProvider? extP;
                                        try {
                                          extP = context.read<FinWiseExtensionsProvider>();
                                        } catch (_) {}
                                        if (extP != null) {
                                          final b = DemoDatasetHelper.resetDemoData(
                                            txProvider: txP,
                                            goalProvider: goalP,
                                            extProvider: extP,
                                            userId: auth.currentUser?.id ?? 'demo_user',
                                          );
                                          _showMessage(
                                            'Demo reset: ${b.transactions.length} transactions, ${b.goals.length} goals & ${b.holdings.length} stocks ready.',
                                          );
                                        }
                                      },
                                      icon: const Icon(Icons.restart_alt, size: 15),
                                      label: const Text('Reset', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                                      style: TextButton.styleFrom(
                                        foregroundColor: isDark
                                            ? const Color(0xFFFCD34D)
                                            : const Color(0xFFB45309),
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 18),
                            _GroupLabel(label: 'ACCOUNT & IDENTITY'),
                            const SizedBox(height: 6),
                            _AccordionGroupCard(
                              isDark: isDark,
                              children: [
                                // Row 1: Personal Details
                                _AccordionRow(
                                  icon: Icons.person_outline_rounded,
                                  iconColor: isDark
                                      ? const Color(0xFF93C5FD)
                                      : AppColors.primary,
                                  title: 'Personal Details',
                                  subtitle:
                                      '${profile.displayName.isNotEmpty ? profile.displayName : "Set name"}${profile.phone.isNotEmpty ? " · ${profile.phone}" : ""}',
                                  isExpanded: _openSection == 'personal',
                                  onTap: () => _toggleSection('personal'),
                                  body: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      TextFormField(
                                        controller: _nameController,
                                        decoration: const InputDecoration(
                                            labelText: 'Full Name'),
                                        onChanged: profile.setDisplayName,
                                        validator: (value) => value == null ||
                                                value.trim().isEmpty
                                            ? 'Display name is required'
                                            : null,
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: _usernameController,
                                        decoration: const InputDecoration(
                                            labelText: 'Username'),
                                        onChanged: profile.setUsername,
                                        validator: (value) =>
                                            RegExp(r'^[A-Za-z0-9_]{3,30}$')
                                                    .hasMatch(
                                                        value?.trim() ?? '')
                                                ? null
                                                : '3-30 letters, numbers, or underscores',
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: _phoneController,
                                        keyboardType: TextInputType.phone,
                                        decoration: const InputDecoration(
                                            labelText: 'Phone Number'),
                                        onChanged: profile.setPhone,
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: _bioController,
                                        maxLength: 160,
                                        maxLines: 2,
                                        decoration: const InputDecoration(
                                          labelText: 'Occupation / Bio',
                                          alignLabelWithHint: true,
                                        ),
                                        onChanged: profile.setBio,
                                        validator: (value) =>
                                            (value?.length ?? 0) <= 160
                                                ? null
                                                : 'Bio must be 160 characters or fewer',
                                      ),
                                      const SizedBox(height: 12),
                                      _InlineSaveButton(
                                        label: 'Save Details',
                                        isSaving: profile.isSaving,
                                        isDisabled: isDemo,
                                        onPressed: () => _save(profile,
                                            sectionLabel: 'Personal details'),
                                      ),
                                    ],
                                  ),
                                ),

                                // Row 2: Account Credentials
                                _AccordionRow(
                                  icon: Icons.mail_outline_rounded,
                                  iconColor: isDark
                                      ? const Color(0xFF93C5FD)
                                      : AppColors.primary,
                                  title: 'Account Credentials',
                                  subtitle: profile.email.isNotEmpty
                                      ? profile.email
                                      : 'Verified email',
                                  isExpanded: _openSection == 'credentials',
                                  onTap: () => _toggleSection('credentials'),
                                  body: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      TextFormField(
                                        initialValue: profile.email,
                                        readOnly: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Email Address',
                                          suffixIcon: Icon(Icons.lock_outline),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Your email is managed securely by FinWise Authentication.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? AppColors.darkTextMuted
                                              : AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Row 3: Appearance & Theme (Light | Dark | System)
                                _AccordionRow(
                                  icon: themeProvider.themeMode ==
                                          ThemeMode.system
                                      ? Icons.brightness_auto_rounded
                                      : (isDark
                                          ? Icons.dark_mode_rounded
                                          : Icons.light_mode_rounded),
                                  iconColor: isDark
                                      ? const Color(0xFFFBBF24)
                                      : const Color(0xFFD97706),
                                  title: 'Appearance',
                                  subtitle: themeProvider.themeMode ==
                                          ThemeMode.system
                                      ? 'Following device appearance (${isDark ? "Dark" : "Light"})'
                                      : (isDark
                                          ? 'Soft Dark Mode active'
                                          : 'Soft Light Mode active'),
                                  isExpanded: _openSection == 'appearance',
                                  onTap: () => _toggleSection('appearance'),
                                  body: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Builder(
                                        builder: (segCtx) =>
                                            SegmentedButton<ThemeMode>(
                                          showSelectedIcon: false,
                                          segments: const [
                                            ButtonSegment<ThemeMode>(
                                              value: ThemeMode.light,
                                              label: Text('Light',
                                                  style:
                                                      TextStyle(fontSize: 12)),
                                              icon: Icon(
                                                  Icons.light_mode_rounded,
                                                  size: 16),
                                            ),
                                            ButtonSegment<ThemeMode>(
                                              value: ThemeMode.dark,
                                              label: Text('Dark',
                                                  style:
                                                      TextStyle(fontSize: 12)),
                                              icon: Icon(
                                                  Icons.dark_mode_rounded,
                                                  size: 16),
                                            ),
                                            ButtonSegment<ThemeMode>(
                                              value: ThemeMode.system,
                                              label: Text('System',
                                                  style:
                                                      TextStyle(fontSize: 12)),
                                              icon: Icon(
                                                  Icons.desktop_windows_rounded,
                                                  size: 16),
                                            ),
                                          ],
                                          selected: {themeProvider.themeMode},
                                          onSelectionChanged:
                                              (selection) async {
                                            final selected = selection.first;
                                            final name =
                                                selected == ThemeMode.dark
                                                    ? 'dark'
                                                    : selected ==
                                                            ThemeMode.system
                                                        ? 'system'
                                                        : 'light';
                                            final platformDark = MediaQuery
                                                    .platformBrightnessOf(
                                                        context) ==
                                                Brightness.dark;
                                            final nextIsDark =
                                                selected == ThemeMode.dark ||
                                                    (selected ==
                                                            ThemeMode.system &&
                                                        platformDark);
                                            profile.setThemePreference(name);
                                            if (nextIsDark != isDark) {
                                              await ThemeRevealHost.transition(
                                                context,
                                                originContext: segCtx,
                                                onSwitch: () => themeProvider
                                                    .setThemeMode(
                                                  selected,
                                                  instantForReveal: true,
                                                ),
                                                fallbackSwitch: () =>
                                                    themeProvider
                                                        .setThemeMode(selected),
                                                onComplete: themeProvider
                                                    .clearSkipMaterialLerp,
                                              );
                                            } else {
                                              await themeProvider
                                                  .setThemeMode(selected);
                                            }
                                          },
                                        ),
                                      ),
                                      if (themeProvider.themeMode ==
                                          ThemeMode.system) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          'Following device appearance (${isDark ? "Dark" : "Light"})',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: isDark
                                                ? AppColors.darkTextMuted
                                                : AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),
                            _GroupLabel(label: 'FINANCE & AI INTELLIGENCE'),
                            const SizedBox(height: 6),
                            _AccordionGroupCard(
                              isDark: isDark,
                              children: [
                                // Row 4: Financial Preferences
                                _AccordionRow(
                                  icon: Icons.account_balance_wallet_outlined,
                                  iconColor: isDark
                                      ? const Color(0xFF34D399)
                                      : AppColors.secondary,
                                  title: 'Financial Preferences',
                                  subtitle:
                                      '${profile.currency} · Budget ${profile.currency} ${profile.monthlyBudget.toStringAsFixed(0)}',
                                  isExpanded: _openSection == 'financial',
                                  onTap: () => _toggleSection('financial'),
                                  body: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      DropdownButtonFormField<String>(
                                        initialValue: profile.currency,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                            labelText: 'Default Currency'),
                                        items: const [
                                          DropdownMenuItem(
                                              value: 'RM',
                                              child: Text('MYR (RM)')),
                                          DropdownMenuItem(
                                              value: 'USD',
                                              child: Text('USD (\$)')),
                                          DropdownMenuItem(
                                              value: 'SGD',
                                              child: Text('SGD (S\$)')),
                                          DropdownMenuItem(
                                              value: 'EUR',
                                              child: Text('EUR (€)')),
                                          DropdownMenuItem(
                                              value: 'GBP',
                                              child: Text('GBP (£)')),
                                        ],
                                        onChanged: (value) {
                                          if (value != null) {
                                            profile.setCurrency(value);
                                          }
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: _budgetController,
                                        focusNode: _budgetFocusNode,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d*\.?\d{0,2}$'),
                                          ),
                                        ],
                                        decoration: const InputDecoration(
                                            labelText: 'Monthly Budget Limit'),
                                        onChanged: (value) {
                                          final trimmed = value.trim();
                                          if (trimmed.isEmpty) return;
                                          final budget =
                                              double.tryParse(trimmed);
                                          if (budget != null && budget >= 0) {
                                            profile.setMonthlyBudget(budget);
                                          }
                                        },
                                        onEditingComplete: () {
                                          final parsed = double.tryParse(
                                              _budgetController.text.trim());
                                          if (parsed != null && parsed >= 0) {
                                            _budgetController.text =
                                                parsed.toStringAsFixed(2);
                                          }
                                          _budgetFocusNode.unfocus();
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      _InlineSaveButton(
                                        label: 'Save Preferences',
                                        isSaving: profile.isSaving,
                                        isDisabled: isDemo,
                                        onPressed: () => _save(profile,
                                            sectionLabel:
                                                'Financial preferences'),
                                      ),
                                    ],
                                  ),
                                ),

                                // Row 5: AI & Smart Preferences + AI Engine Roadmap Card
                                _AccordionRow(
                                  icon: Icons.auto_awesome_outlined,
                                  iconColor: isDark
                                      ? const Color(0xFFA5B4FC)
                                      : const Color(0xFF4F46E5),
                                  title: 'AI & Smart Preferences',
                                  subtitle: (profile.aiInsightsEnabled &&
                                          profile.overspendingAlertsEnabled)
                                      ? 'Insights & Alerts active'
                                      : 'Custom smart alert rules',
                                  isExpanded: _openSection == 'ai',
                                  onTap: () => _toggleSection('ai'),
                                  body: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SwitchListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: const Text(
                                          'AI Spending Insights',
                                          style: TextStyle(fontSize: 14),
                                        ),
                                        value: profile.aiInsightsEnabled,
                                        onChanged: profile.setAiInsightsEnabled,
                                      ),
                                      SwitchListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: const Text(
                                          'Overspending Alerts',
                                          style: TextStyle(fontSize: 14),
                                        ),
                                        value:
                                            profile.overspendingAlertsEnabled,
                                        onChanged: profile
                                            .setOverspendingAlertsEnabled,
                                      ),
                                      const SizedBox(height: 10),
                                      _AiRoadmapCard(isDark: isDark),
                                      const SizedBox(height: 12),
                                      _InlineSaveButton(
                                        label: 'Save AI Settings',
                                        isSaving: profile.isSaving,
                                        isDisabled: isDemo,
                                        onPressed: () => _save(profile,
                                            sectionLabel: 'AI preferences'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),
                            _GroupLabel(label: 'DATA & SECURITY'),
                            const SizedBox(height: 6),
                            _AccordionGroupCard(
                              isDark: isDark,
                              children: [
                                // Row 6: Account Actions
                                _AccordionRow(
                                  icon: Icons.folder_zip_outlined,
                                  iconColor: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.textMuted,
                                  title: 'Account Actions',
                                  subtitle: 'Export JSON data & backups',
                                  isExpanded: _openSection == 'actions',
                                  onTap: () => _toggleSection('actions'),
                                  body: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      FilledButton.icon(
                                        onPressed: () => Navigator.of(context).pushNamed('/report-preview'),
                                        icon: const Icon(Icons.assessment_outlined, size: 18),
                                        label: const Text('Report Preview & Export (PDF/CSV/MD)'),
                                        style: FilledButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      OutlinedButton.icon(
                                        onPressed: _isExporting
                                            ? null
                                            : () => _export(profile),
                                        icon: const Icon(
                                            Icons.download_rounded,
                                            size: 18),
                                        label: Text(_isExporting
                                            ? 'Exporting...'
                                            : 'Export All Financial Data (JSON)'),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _AccordionRow(
                                  icon: Icons.shield_outlined,
                                  iconColor: isDark
                                      ? const Color(0xFF93C5FD)
                                      : AppColors.primary,
                                  title: 'Data & Privacy',
                                  subtitle:
                                      'What we store, AI processing, and account controls',
                                  isExpanded: _openSection == 'privacy',
                                  onTap: () => _toggleSection('privacy'),
                                  body: _DataPrivacyExplanation(
                                    isDark: isDark,
                                    onPrivacyPolicyTap: () =>
                                        Navigator.of(context)
                                            .pushNamed('/privacy-policy'),
                                  ),
                                ),
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  leading: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: privacyIconColor.withValues(
                                          alpha: isDark ? 0.16 : 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.privacy_tip_outlined,
                                      size: 19,
                                      color: privacyIconColor,
                                    ),
                                  ),
                                  title: const Text(
                                    'Privacy Policy',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: const Text(
                                    'How FinWise collects and uses your data',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  trailing:
                                      const Icon(Icons.chevron_right_rounded),
                                  onTap: () => Navigator.of(context)
                                      .pushNamed('/privacy-policy'),
                                ),
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 4),
                                  leading: Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: privacyIconColor.withValues(
                                          alpha: isDark ? 0.2 : 0.1),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      Icons.gavel_rounded,
                                      size: 20,
                                      color: privacyIconColor,
                                    ),
                                  ),
                                  title: const Text(
                                    'Terms of Use',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: const Text(
                                    'Usage terms, disclaimers & responsibilities',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  trailing:
                                      const Icon(Icons.chevron_right_rounded),
                                  onTap: () =>
                                      Navigator.of(context).pushNamed('/terms'),
                                ),

                                // Row 7: Danger Zone (Clean Dark-Rose Styling in Dark Mode)
                                _AccordionRow(
                                  icon: Icons.warning_amber_rounded,
                                  iconColor: isDark
                                      ? const Color(0xFFFB7185)
                                      : AppColors.alertCoral,
                                  iconBgColor: isDark
                                      ? const Color(0xFF881337)
                                          .withValues(alpha: 0.4)
                                      : const Color(0xFFFEE2E2),
                                  rowBgColor: isDark
                                      ? const Color(0xFF4C0519)
                                          .withValues(alpha: 0.28)
                                      : const Color(0xFFFEF2F2)
                                          .withValues(alpha: 0.65),
                                  titleColor: isDark
                                      ? const Color(0xFFFB7185)
                                      : const Color(0xFFDC2626),
                                  subtitleColor: isDark
                                      ? const Color(0xFFFDA4AF)
                                          .withValues(alpha: 0.8)
                                      : const Color(0xFFEF4444)
                                          .withValues(alpha: 0.8),
                                  title: 'Danger Zone',
                                  subtitle: 'Delete profile & cloud data',
                                  isExpanded: _openSection == 'danger',
                                  onTap: () => _toggleSection('danger'),
                                  body: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        'Permanently delete your FinWise account, transactions, and savings goals. This action cannot be undone.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? const Color(0xFFFDA4AF)
                                              : const Color(0xFF991B1B),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      FilledButton.icon(
                                        onPressed: _deleteAccount,
                                        icon: const Icon(
                                            Icons.delete_forever_rounded,
                                            size: 18),
                                        label: const Text(
                                            'Delete Profile & Account'),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppColors.alertCoral,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            // Dedicated Standalone Log Out Button
                            const SizedBox(height: 18),
                            OutlinedButton.icon(
                              onPressed: _handleSignOut,
                              icon: Icon(
                                Icons.logout_rounded,
                                size: 18,
                                color: isDark
                                    ? const Color(0xFFFB7185)
                                    : const Color(0xFFDC2626),
                              ),
                              label: Text(
                                'Log Out',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? const Color(0xFFFB7185)
                                      : const Color(0xFFDC2626),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                backgroundColor: isDark
                                    ? const Color(0xFF4C0519)
                                        .withValues(alpha: 0.25)
                                    : const Color(0xFFFEF2F2),
                                side: BorderSide(
                                  color: isDark
                                      ? const Color(0xFF9F1239)
                                          .withValues(alpha: 0.6)
                                      : const Color(0xFFFECACA),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Material(
                              color: isDark
                                  ? AppColors.darkCard
                                  : AppColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () async {
                                  final feed =
                                      await AppUpdateService.fetchUpdates(
                                    forceRefresh: true,
                                  );
                                  if (!context.mounted) return;
                                  final entry = feed.latestEntry ??
                                      AppUpdateService
                                          .defaultFeed.updates.first;
                                  await showAppUpdateDetailsDialog(
                                    context,
                                    entry: entry,
                                    feed: feed,
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.darkBorder
                                          : AppColors.borderNeutral,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.new_releases_outlined,
                                        size: 20,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'FinWise ${AppUpdateService.currentVersion}',
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: isDark
                                                    ? AppColors.darkTextPrimary
                                                    : AppColors.onSurface,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'View release notes & check for updates',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: isDark
                                                    ? AppColors.darkTextMuted
                                                    : AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: isDark
                                            ? AppColors.darkTextMuted
                                            : AppColors.textMuted,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 88),
                          ],
                        ),
                      ),
                    ),
                  ),
          );
        },
    );

    if (existingProfileProvider != null) {
      return content;
    }

    return ChangeNotifierProvider(
      create: (_) {
        final provider = ProfileProvider();
        provider.load(context.read<AuthService>());
        return provider;
      },
      child: content,
    );
  }
}

class _ProfileHeroCard extends StatelessWidget {
  final String initial;
  final String? avatarUrl;
  final Uint8List? avatarBytes;
  final String displayName;
  final String email;
  final String currency;
  final int txCount;
  final int goalsCount;
  final VoidCallback onPickAvatar;

  const _ProfileHeroCard({
    required this.initial,
    required this.avatarUrl,
    required this.avatarBytes,
    required this.displayName,
    required this.email,
    required this.currency,
    required this.txCount,
    required this.goalsCount,
    required this.onPickAvatar,
  });

  @override
  Widget build(BuildContext context) {
    Widget avatar;
    if (avatarBytes != null) {
      avatar = CircleAvatar(
        radius: 38,
        backgroundImage: MemoryImage(avatarBytes!),
      );
    } else if (avatarUrl != null &&
        avatarUrl!.isNotEmpty &&
        avatarUrl!.startsWith('http')) {
      avatar = CircleAvatar(
        radius: 38,
        backgroundImage: NetworkImage(avatarUrl!),
      );
    } else {
      avatar = CircleAvatar(
        radius: 38,
        backgroundColor: Colors.white,
        child: Text(
          initial,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00236F), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00236F).withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.35)),
                ),
                child: avatar,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: InkWell(
                  onTap: onPickAvatar,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.secondaryFixed,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.photo_camera_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFF34D399).withValues(alpha: 0.5)),
                ),
                child: const Text(
                  '● FinWise Verified',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6EE7B7),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$currency (Default)',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 3-Column Mini Stats Bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _HeroStat(
                        label: 'Transactions', value: txCount.toString()),
                  ),
                  VerticalDivider(
                      color: Colors.white.withValues(alpha: 0.2), width: 1),
                  Expanded(
                    child:
                        _HeroStat(label: 'Goals', value: goalsCount.toString()),
                  ),
                  VerticalDivider(
                      color: Colors.white.withValues(alpha: 0.2), width: 1),
                  Expanded(
                    child: _HeroStat(label: 'Currency', value: currency),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;

  const _HeroStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}

class _GroupLabel extends StatelessWidget {
  final String label;

  const _GroupLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkTextMuted
              : AppColors.textMuted,
        ),
      ),
    );
  }
}

class _AccordionGroupCard extends StatelessWidget {
  final bool isDark;
  final List<Widget> children;

  const _AccordionGroupCard({required this.isDark, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderNeutral,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  color:
                      isDark ? AppColors.darkBorder : const Color(0xFFF1F5F9),
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _AccordionRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color? iconBgColor;
  final Color? rowBgColor;
  final Color? titleColor;
  final Color? subtitleColor;
  final String title;
  final String subtitle;
  final bool isExpanded;
  final VoidCallback onTap;
  final Widget body;

  const _AccordionRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isExpanded,
    required this.onTap,
    required this.body,
    this.iconBgColor,
    this.rowBgColor,
    this.titleColor,
    this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: rowBgColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: iconBgColor ??
                          iconColor.withValues(alpha: isDark ? 0.16 : 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 19, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: titleColor ??
                                (isDark
                                    ? const Color(0xFFF1F5F9)
                                    : AppColors.onSurface),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: subtitleColor ??
                                (isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.25 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: titleColor ??
                          (isDark
                              ? AppColors.darkTextMuted
                              : AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: body,
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}

class _DataPrivacyExplanation extends StatelessWidget {
  const _DataPrivacyExplanation({
    required this.isDark,
    required this.onPrivacyPolicyTap,
  });

  final bool isDark;
  final VoidCallback onPrivacyPolicyTap;

  @override
  Widget build(BuildContext context) {
    final bodyColor =
        isDark ? const Color(0xFFCBD5E1) : AppColors.onSurfaceVariant;
    final headingColor = isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface;

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Text(
            text,
            style: TextStyle(
              color: headingColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        );

    Widget bullet(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Icon(
                  Icons.circle,
                  size: 5,
                  color: isDark ? const Color(0xFF93C5FD) : AppColors.primary,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    color: bodyColor,
                    fontSize: 12,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Your financial data belongs to you. Here is a summary of what we store, how AI features process your data, and how you can manage your account.',
          style: TextStyle(color: bodyColor, fontSize: 12, height: 1.55),
        ),
        heading('What Data Is Stored'),
        bullet(
            'Account profile & auth info: email, display name, username, phone, occupation, avatar image (stored in Supabase Storage avatars bucket), and authentication identifiers.'),
        bullet(
            'Financial records: transactions (amount, category, merchant, date, receipt items), currency, monthly budget, and savings goals.'),
        bullet(
            'Preferences & local cache: theme, AI insights toggle, overspending alerts toggle, and essential session tokens cached locally (SharedPreferences on mobile / localStorage & sessionStorage on web) to keep you signed in.'),
        bullet(
            "Cloud storage is managed in Supabase PostgreSQL over HTTPS/TLS with Row Level Security (RLS) isolating each user's data. We do not sell, rent, or trade your personal or financial data to advertisers or data brokers."),
        heading('What Is Processed by AI'),
        bullet(
            'AI features run on-demand only through our backend API (/api/ai-purchase-insights, /api/scan-receipt, /api/ai-chat) — never directly from the app client.'),
        bullet(
            'Depending on the feature you trigger, requests are processed using Google Gemini or OpenAI.'),
        bullet(
            'Only the data required for that action is sent: recent transaction summaries (amount, category, merchant, date) with currency, uploaded receipt images, or your chat messages.'),
        bullet(
            'AI-generated insights are for reference only — please review amounts and categories before saving or acting on them.'),
        heading('How Account Data Is Managed'),
        bullet(
            'Edit Profile: Update your profile details and preferences directly in the app.'),
        bullet(
            'Export Data: Export your personal profile data in JSON format anytime from your Profile page.'),
        bullet(
            'Sign Out: Signing out ends your session and clears locally cached session data.'),
        bullet(
            'Delete Account: Permanent account deletion removes your cloud records (transactions, savings goals, and profile) and clears local caches. This action is irreversible. (Shared Demo accounts are restricted from editing or deletion.)'),
        const SizedBox(height: 4),
        TextButton(
          onPressed: onPrivacyPolicyTap,
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.zero,
            foregroundColor:
                isDark ? const Color(0xFF93C5FD) : AppColors.primary,
          ),
          child: const Text(
            'For full details, view our Privacy Policy.',
            softWrap: true,
          ),
        ),
      ],
    );
  }
}

class _InlineSaveButton extends StatelessWidget {
  final String label;
  final bool isSaving;
  final bool isDisabled;
  final VoidCallback onPressed;

  const _InlineSaveButton({
    required this.label,
    required this.isSaving,
    required this.isDisabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: (isSaving || isDisabled) ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: isSaving
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white),
            )
          : Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

class _AiRoadmapCard extends StatelessWidget {
  final bool isDark;

  const _AiRoadmapCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceHigh : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.memory_rounded,
                size: 16,
                color: isDark ? const Color(0xFFA5B4FC) : AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'AI ENGINE & ROADMAP',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: isDark ? const Color(0xFFA5B4FC) : AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _ScaleChip(label: '3,500+ MY Merchant Rules', isDark: isDark),
              _ScaleChip(label: '1,800+ OCR Fixtures', isDark: isDark),
              _ScaleChip(label: '3,000+ Forecast Vectors', isDark: isDark),
            ],
          ),
          const SizedBox(height: 10),
          _RoadmapRow(
              title: 'DuitNow & Bank Auto-Capture',
              tag: 'Planned',
              isDark: isDark),
          _RoadmapRow(
              title: 'Payday Goal-Sweep Rules',
              tag: 'In Research',
              isDark: isDark),
          _RoadmapRow(
              title: 'Item-Level Price Inflation Tracker',
              tag: 'Beta',
              isDark: isDark),
        ],
      ),
    );
  }
}

class _ScaleChip extends StatelessWidget {
  final String label;
  final bool isDark;

  const _ScaleChip({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceHigh
            : AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: isDark ? const Color(0xFFCBD5E1) : AppColors.primary,
        ),
      ),
    );
  }
}

class _RoadmapRow extends StatelessWidget {
  final String title;
  final String tag;
  final bool isDark;

  const _RoadmapRow({
    required this.title,
    required this.tag,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 11.5,
                color: isDark ? const Color(0xFFCBD5E1) : AppColors.onSurface,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: tag == 'Beta'
                  ? const Color(0xFF10B981).withValues(alpha: 0.16)
                  : (isDark
                      ? AppColors.darkBorder
                      : const Color(0xFFE2E8F0)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              tag,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: tag == 'Beta'
                    ? (isDark
                        ? const Color(0xFF34D399)
                        : const Color(0xFF047857))
                    : (isDark
                        ? AppColors.darkTextMuted
                        : const Color(0xFF475569)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

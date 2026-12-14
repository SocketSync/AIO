import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../providers/currency_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/auth_service.dart';
import '../services/profile_export_service.dart';
import '../theme/app_theme.dart';
import '../widgets/profile/danger_zone_modal.dart';
import '../widgets/profile/data_privacy_section.dart';
import '../widgets/responsive_page_container.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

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
  bool _isExporting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _syncControllers(ProfileProvider profile) {
    _nameController.text = profile.displayName;
    _usernameController.text = profile.username;
    _bioController.text = profile.bio;
    _phoneController.text = profile.phone;
    _budgetController.text = profile.monthlyBudget.toStringAsFixed(2);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.alertCoral : AppColors.secondary,
      ),
    );
  }

  Future<void> save(ProfileProvider profile) async {
    final auth = context.read<AuthService>();
    if (auth.isDemoUser) {
      showDemoRestrictedDialog();
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    final success = await profile.save(auth);
    if (!mounted) return;
    if (success) {
      final theme = context.read<ThemeProvider>();
      await theme.setThemeMode(themeMode(profile.themePreference));
      if (mounted) {
        try {
          await context
              .read<CurrencyProvider>()
              .syncFromProfile(profile.currency);
        } on ProviderNotFoundException {
          // CurrencyProvider may be absent in isolated widget tests.
        }
      }
      if (!mounted) return;
      _showMessage('Profile updated successfully.');
    } else {
      _showMessage(profile.errorMessage ?? 'Failed to update profile.',
          isError: true);
    }
  }

  /// AIO-138 / AIO-131: Displays a restriction dialog blocking profile modifications on the demo account.
  void showDemoRestrictedDialog() {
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
          'On the demo account, profile information is read-only and cannot be edited or deleted. Register a personal account to customize your profile.',
          style: TextStyle(fontSize: 13, height: 1.5),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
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

  Future<void> reset(ProfileProvider profile) async {
    await profile.reset();
    if (!mounted) return;
    _syncControllers(profile);
  }

  Future<void> export(ProfileProvider profile) async {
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

  Future<void> deleteAccount() async {
    final auth = context.read<AuthService>();
    if (auth.isDemoUser) {
      showDemoRestrictedDialog();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DangerZoneModal(authService: auth),
    );
    if (confirmed != true || !mounted) return;
    context.read<TransactionProvider>().clear();
    context.read<SavingsGoalProvider>().clear();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }

  ThemeMode themeMode(String value) {
    if (value == 'light') return ThemeMode.light;
    if (value == 'dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final isDemo = auth.isDemoUser;

    return ChangeNotifierProvider(
      create: (_) {
        final provider = ProfileProvider();
        provider.load(auth);
        return provider;
      },
      child: Consumer<ProfileProvider>(
        builder: (context, profile, _) {
          if (!profile.isLoading &&
              _nameController.text.isEmpty &&
              profile.displayName.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _syncControllers(profile);
            });
          }

          final initial = profile.displayName.isNotEmpty
              ? profile.displayName.characters.first.toUpperCase()
              : 'U';

          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Profile & Settings',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                TextButton(
                  onPressed: !isDemo && profile.isDirty && !profile.isSaving
                      ? () => reset(profile)
                      : null,
                  child: const Text('Reset'),
                ),
                Tooltip(
                  message: isDemo
                      ? 'Demo account profile is read-only'
                      : 'Save profile changes',
                  child: TextButton(
                    onPressed: !isDemo && profile.isDirty && !profile.isSaving
                        ? () => save(profile)
                        : null,
                    child: profile.isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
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
                            if (isDemo) ...[
                              _DemoReadOnlyBanner(),
                              const SizedBox(height: AppTheme.sectionSpacing),
                            ],
                            _ProfileHeader(
                              initial: initial,
                              avatarUrl: profile.avatarUrl,
                              avatarBytes: profile.avatarBytes,
                              displayName: profile.displayName,
                              email: profile.email,
                              isReadOnly: isDemo,
                              onPickAvatar: isDemo
                                  ? null
                                  : () async {
                                      final error = await profile.pickAvatar();
                                      if (error != null && mounted) {
                                        _showMessage(error, isError: true);
                                      }
                                    },
                            ),
                            const SizedBox(height: AppTheme.sectionSpacing),
                            _SectionCard(
                              title: 'Personal Details',
                              icon: Icons.person,
                              children: [
                                TextFormField(
                                  controller: _nameController,
                                  enabled: !isDemo,
                                  decoration: const InputDecoration(
                                      labelText: 'Display Name'),
                                  onChanged: profile.setDisplayName,
                                  validator: (value) =>
                                      value == null || value.trim().isEmpty
                                          ? 'Display name is required'
                                          : null,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _usernameController,
                                  enabled: !isDemo,
                                  decoration: const InputDecoration(
                                      labelText: 'Username'),
                                  onChanged: profile.setUsername,
                                  validator: (value) =>
                                      RegExp(r'^[A-Za-z0-9_]{3,30}$')
                                              .hasMatch(value?.trim() ?? '')
                                          ? null
                                          : '3-30 letters, numbers, or underscores',
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _bioController,
                                  enabled: !isDemo,
                                  maxLength: 160,
                                  maxLines: 3,
                                  decoration: const InputDecoration(
                                    labelText: 'Bio',
                                    alignLabelWithHint: true,
                                  ),
                                  onChanged: profile.setBio,
                                  validator: (value) =>
                                      (value?.length ?? 0) <= 160
                                          ? null
                                          : 'Bio must be 160 characters or fewer',
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _phoneController,
                                  enabled: !isDemo,
                                  keyboardType: TextInputType.phone,
                                  decoration: const InputDecoration(
                                      labelText: 'Phone Number'),
                                  onChanged: profile.setPhone,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.sectionSpacing),
                            _SectionCard(
                              title: 'Account',
                              icon: Icons.mail,
                              children: [
                                TextFormField(
                                  initialValue: profile.email,
                                  readOnly: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    suffixIcon: Icon(Icons.lock_outline),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.sectionSpacing),
                            _SectionCard(
                              title: 'Appearance & Notifications',
                              icon: Icons.tune,
                              children: [
                                DropdownButtonFormField<String>(
                                  initialValue: profile.themePreference,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                      labelText: 'Theme'),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'light', child: Text('Light')),
                                    DropdownMenuItem(
                                        value: 'dark', child: Text('Dark')),
                                    DropdownMenuItem(
                                        value: 'system', child: Text('System')),
                                  ],
                                  onChanged: isDemo
                                      ? null
                                      : (value) {
                                          if (value != null) {
                                            profile.setThemePreference(value);
                                          }
                                        },
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text(
                                    'AI Spending Insights',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  value: profile.aiInsightsEnabled,
                                  onChanged: isDemo
                                      ? null
                                      : profile.setAiInsightsEnabled,
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text(
                                    'Overspending Alerts',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  value: profile.overspendingAlertsEnabled,
                                  onChanged: isDemo
                                      ? null
                                      : profile.setOverspendingAlertsEnabled,
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  initialValue: profile.currency,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                      labelText: 'Currency'),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'RM', child: Text('RM')),
                                    DropdownMenuItem(
                                        value: 'USD', child: Text('USD')),
                                    DropdownMenuItem(
                                        value: 'SGD', child: Text('SGD')),
                                    DropdownMenuItem(
                                        value: 'EUR', child: Text('EUR')),
                                    DropdownMenuItem(
                                        value: 'GBP', child: Text('GBP')),
                                  ],
                                  onChanged: isDemo
                                      ? null
                                      : (value) {
                                          if (value != null) {
                                            profile.setCurrency(value);
                                          }
                                        },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _budgetController,
                                  enabled: !isDemo,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  decoration: const InputDecoration(
                                      labelText: 'Monthly Budget'),
                                  onChanged: (value) {
                                    final budget = double.tryParse(value);
                                    if (budget != null) {
                                      profile.setMonthlyBudget(budget);
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.sectionSpacing),
                            DataPrivacySection(
                              isExporting: _isExporting,
                              onExport: () => export(profile),
                            ),
                            const SizedBox(height: AppTheme.sectionSpacing),
                            _DangerZone(
                              isReadOnly: isDemo,
                              onDelete: deleteAccount,
                            ),
                            const SizedBox(height: 80),
                          ],
                        ),
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _DemoReadOnlyBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('demoReadOnlyBanner'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.alertCoralSubtle,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.alertCoral.withValues(alpha: 0.4)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: AppColors.alertCoral, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Demo Profile is Read-Only',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.alertCoral,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Profile edits, password changes, and account deletion are disabled on the shared demo account.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String initial;
  final String? avatarUrl;
  final Uint8List? avatarBytes;
  final String displayName;
  final String email;
  final bool isReadOnly;
  final VoidCallback? onPickAvatar;

  const _ProfileHeader({
    required this.initial,
    required this.avatarUrl,
    required this.avatarBytes,
    required this.displayName,
    required this.email,
    this.isReadOnly = false,
    required this.onPickAvatar,
  });

  @override
  Widget build(BuildContext context) {
    Widget avatar;
    final url = avatarUrl;
    if (avatarBytes != null) {
      avatar = CircleAvatar(
        radius: 44,
        backgroundImage: MemoryImage(avatarBytes!),
      );
    } else if (url != null && url.isNotEmpty) {
      avatar = CircleAvatar(
        radius: 44,
        backgroundImage: url.startsWith('http') ? NetworkImage(url) : null,
        child: url.startsWith('http')
            ? null
            : Text(initial,
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      );
    } else {
      avatar = CircleAvatar(
        radius: 44,
        child: Text(initial,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.cardPadding),
        child: Column(
          children: [
            Stack(
              children: [
                avatar,
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Tooltip(
                    message: isReadOnly
                        ? 'Avatar upload disabled on demo account'
                        : 'Upload avatar',
                    child: IconButton(
                      onPressed: onPickAvatar,
                      icon: const Icon(Icons.photo_camera),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DangerZone extends StatelessWidget {
  final bool isReadOnly;
  final VoidCallback onDelete;

  const _DangerZone({
    this.isReadOnly = false,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.alertCoralSubtle,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.alertCoral),
      ),
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.delete_forever, color: AppColors.alertCoral),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Danger Zone',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.alertCoral,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isReadOnly
                          ? 'Account deletion is disabled for the demo profile'
                          : 'Permanently delete your account and data',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Tooltip(
            message: isReadOnly
                ? 'Demo account cannot be deleted'
                : 'Delete your account permanently',
            child: FilledButton(
              onPressed: isReadOnly ? null : onDelete,
              style:
                  FilledButton.styleFrom(backgroundColor: AppColors.alertCoral),
              child: const Text(
                'Delete Account',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

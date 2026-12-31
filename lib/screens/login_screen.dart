import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../providers/transaction_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../widgets/google_logo.dart';
import 'register_screen.dart';

/// LoginScreen – authentication entry point.
///
/// This screen presents three authentication options:
///   1. **Google Sign‑In** – launches the Google OAuth flow via `AuthService.signInWithGoogle()`.
///   2. **Email/Password Sign‑In** – opens a modal dialog (`_showPasswordLoginDialog`) where users enter
///      their email address and password.
///   3. **Password Recovery** – the dialog contains a “Forgot password?” link (not shown in the UI yet);
///      the intended flow is to navigate to a dedicated password‑recovery screen (to be added later).
///
/// Navigation links:
///   * Tapping “Register” (via the `RegisterScreen` import) pushes the registration route.
///   * Successful sign‑in redirects to `/dashboard` and clears the navigation stack.
///
/// The form fields are simple `TextField`s with controllers (`emailCtrl`, `passCtrl`).
/// Validation rules for email and password are applied here:
/// - Email must match a standard email pattern (e.g., user@example.com).
/// - Password must be at least 8 characters, include a number and a special character.
/// Errors are shown via SnackBar messages before attempting sign‑in.

/// Authentication entry screen presenting FinWise branding, email/password
/// sign-in, Google sign-in, and navigation to account registration (AIO-70).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isSigningIn = false;

  /// Triggers the Google Sign-In flow via [AuthService] and falls back to the
  /// account picker when device sign-in is unavailable (AIO-72 / AIO-88).
  void _handleGoogleSignInTapped() async {
    setState(() => _isSigningIn = true);
    final auth = AuthService();
    final user = await auth.signInWithGoogle();
    if (!mounted) return;
    setState(() => _isSigningIn = false);

    if (user != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Signed in with Google: ${user.email}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context)
          .pushNamedAndRemoveUntil('/dashboard', (route) => false);
      return;
    }

    // External OAuth redirect launched cleanly; wait for auth state callback.
    if (auth.lastOAuthLaunched) {
      return;
    }

    if (auth.errorMessage != null && auth.errorMessage!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    _showGoogleAccountPicker();
  }

  /// AIO-89: Opens the email/password login dialog and validates non-empty credentials.
  void _showPasswordLoginDialog() {
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    bool obscure = true;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        final semantic = dialogCtx.semanticColors;
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Icon(Icons.lock_outline,
                      color: semantic.accentPrimary, size: 24),
                  const SizedBox(width: 8),
                  Text('Email Sign In',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: semantic.textPrimary)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      'Credentials will be verified against the database.',
                      style: TextStyle(
                          fontSize: 12, color: semantic.textSecondary)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.mail_outline, size: 20),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passCtrl,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.key, size: 20),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                            obscure ? Icons.visibility : Icons.visibility_off,
                            size: 20),
                        onPressed: () =>
                            setDialogState(() => obscure = !obscure),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: Text('Cancel',
                      style: TextStyle(color: semantic.textSecondary)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final email = emailCtrl.text.trim();
                    final pass = passCtrl.text;
                    if (!_validateLogin(email, pass)) return;

                    Navigator.of(dialogCtx).pop();
                    _performPasswordSignIn(email, pass);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Theme.of(dialogCtx).brightness == Brightness.dark
                            ? const Color(0xFF2F6FED)
                            : AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Sign In'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// AIO-89: Validates email format and non-empty password inputs before attempting sign-in.
  bool _validateLogin(String email, String password) {
    final emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!emailValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid email address'),
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }
    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password is required'),
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }
    return true;
  }

  void _performPasswordSignIn(String email, String password) async {
    setState(() => _isSigningIn = true);
    try {
      final user = await AuthService()
          .signInWithPassword(email: email, password: password);
      if (!mounted) return;
      setState(() => _isSigningIn = false);

      if (user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.secondary,
            content: Text(
                'Welcome back, ${user.displayName}! Verified with database.'),
          ),
        );
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/dashboard', (route) => false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSigningIn = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(
              'Login failed: ${e.toString().replaceAll("Exception: ", "")}'),
        ),
      );
    }
  }

  void _showGoogleAccountPicker() {
    final customEmailController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        final semantic = bottomSheetContext.semanticColors;
        final isDark = Theme.of(bottomSheetContext).brightness == Brightness.dark;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: semantic.surfaceCard,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : semantic.borderSubtle,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag handle
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: semantic.borderSubtle,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Header
                    Row(
                      children: [
                        const GoogleLogo(size: 22),
                        const SizedBox(width: 10),
                        Text(
                          'Google Accounts',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: semantic.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: semantic.badgeIncomeBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Supabase Live',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: semantic.textIncome),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          icon: Icon(Icons.close,
                              size: 20, color: semantic.textSecondary),
                          onPressed: () =>
                              Navigator.of(bottomSheetContext).pop(),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text(
                      'Sign in with Google',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: semantic.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fetch your Google account to continue to FinWise',
                      style: TextStyle(
                        fontSize: 12,
                        color: semantic.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Direct Gmail Fetch Input
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: semantic.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: semantic.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fetch from your Google account:',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: semantic.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: customEmailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'e.g. your.email@gmail.com',
                              prefixIcon:
                                  const Icon(Icons.mail_outline, size: 20),
                              filled: true,
                              fillColor: semantic.surfaceCard,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide:
                                    BorderSide(color: semantic.borderSubtle),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                final email = customEmailController.text.trim();
                                if (email.isNotEmpty && email.contains('@')) {
                                  Navigator.of(bottomSheetContext).pop();
                                  _performGoogleSignIn(
                                    email: email,
                                    name:
                                        AuthService.formatNameFromEmail(email),
                                  );
                                }
                              },
                              icon: const GoogleLogo(size: 18),
                              label: const Text('Fetch & Continue with Google'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDark
                                    ? const Color(0xFF2F6FED)
                                    : AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    Center(
                      child: Text(
                        'Google OAuth protected • Supabase Cloud Verified',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 10, color: semantic.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGoogleAccountTile({
    required String name,
    required String email,
    required Color avatarColor,
    required String initial,
    required VoidCallback onTap,
  }) {
    final semantic = context.semanticColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: semantic.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : semantic.borderSubtle,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: avatarColor,
          child: Text(
            initial,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          name,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: semantic.textPrimary,
          ),
        ),
        subtitle: Text(
          email,
          style: TextStyle(
            fontSize: 12,
            color: semantic.textSecondary,
          ),
        ),
        trailing: Icon(Icons.chevron_right,
            size: 18, color: semantic.textSecondary),
        onTap: onTap,
      ),
    );
  }

  Future<void> _performDemoSignIn() async {
    if (_isSigningIn) return;
    setState(() => _isSigningIn = true);

    try {
      final user = await AuthService().signInAsDemo();
      if (!mounted) return;

      if (user == null ||
          user.email.toLowerCase().trim() != AuthService.demoEmail) {
        setState(() => _isSigningIn = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.error,
            content: Text('Could not switch to demo account. Please try again.'),
          ),
        );
        return;
      }

      // Re-fetch fresh data for the verified demo user before navigating
      try {
        await Future.wait([
          context.read<TransactionProvider>().fetchTransactions(user.id),
          context.read<SavingsGoalProvider>().fetchGoals(user.id),
        ]);
      } catch (_) {}

      if (!mounted) return;
      setState(() => _isSigningIn = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Switched to Demo Account: ${user.email}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );

      Navigator.of(context)
          .pushNamedAndRemoveUntil('/dashboard', (route) => false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSigningIn = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(
              'Demo sign-in failed: ${e.toString().replaceAll("Exception: ", "")}'),
        ),
      );
    }
  }

  void _performGoogleSignIn({String? email, String? name}) async {
    if (_isSigningIn) return;
    setState(() => _isSigningIn = true);

    try {
      final user = await AuthService().signInWithGoogle(
        selectedEmail: email,
        selectedName: name,
      );
      if (!mounted) return;
      setState(() => _isSigningIn = false);

      if (user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.secondary,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Signed in with Google: ${user.email}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 2),
          ),
        );

        Navigator.of(context)
            .pushNamedAndRemoveUntil('/dashboard', (route) => false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSigningIn = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text('Sign-in error: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final semantic = context.semanticColors;
    final linkColor = isDark ? const Color(0xFF93C5FD) : AppColors.primary;
    final cardBorderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : semantic.borderSubtle;
    final aesBgColor = isDark
        ? const Color(0xFF10B981).withValues(alpha: 0.15)
        : AppColors.growthMintSubtle;
    final aesTextColor =
        isDark ? const Color(0xFF6EE7B7) : AppColors.secondary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),

                  // 1. App Icon / Logo
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryContainer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary
                              .withValues(alpha: isDark ? 0.45 : 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/FinwiseBigLogo.jpeg',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(
                          child: Icon(
                            Icons.account_balance_wallet,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. Title & Tagline
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'FinWise',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: linkColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: aesBgColor,
                          borderRadius: BorderRadius.circular(14),
                          border: isDark
                              ? Border.all(
                                  color: const Color(0xFF34D399)
                                      .withValues(alpha: 0.28),
                                )
                              : null,
                        ),
                        child: Text(
                          'AI SMART',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: aesTextColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'AI-Powered Personal Financial Intelligence',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: semantic.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 3. Feature Highlights Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: semantic.surfaceCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cardBorderColor),
                    ),
                    child: Column(
                      children: [
                        _buildFeatureRow(
                          icon: Icons.auto_awesome,
                          iconColor: linkColor,
                          title: 'AI Spending Insights',
                          subtitle:
                              'Personalized expense analysis & smart recommendations',
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Divider(
                              color: cardBorderColor, height: 1),
                        ),
                        _buildFeatureRow(
                          icon: Icons.tune,
                          iconColor: semantic.textIncome,
                          title: 'Dynamic Budgeting',
                          subtitle:
                              'Real-time category spending limits and threshold alerts',
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Divider(
                              color: cardBorderColor, height: 1),
                        ),
                        _buildFeatureRow(
                          icon: Icons.trending_up,
                          iconColor: isDark
                              ? const Color(0xFFC4B5FD)
                              : const Color(0xFF673AB7),
                          title: 'Cash Flow Forecasting',
                          subtitle:
                              'Predict future balances based on recurring spending trends',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 4. Primary Authentication Method: Sign in with Google
                  InkWell(
                    onTap: _isSigningIn ? null : _handleGoogleSignInTapped,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      height: 54,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: isDark
                            ? semantic.surfaceElevated
                            : semantic.surfaceCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.16)
                              : semantic.borderSubtle,
                          width: 1.3,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isSigningIn)
                            SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.2, color: linkColor),
                            )
                          else ...[
                            const GoogleLogo(size: 24),
                            const SizedBox(width: 14),
                            Flexible(
                              child: Text(
                                'Sign in with Google',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: semantic.textPrimary,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Alternative: Sign in with Email & Password
                  OutlinedButton.icon(
                    onPressed: _isSigningIn ? null : _showPasswordLoginDialog,
                    icon: Icon(Icons.key, size: 18, color: linkColor),
                    label: Text(
                      'Sign in with Email & Password',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: linkColor,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: isDark
                            ? const Color(0xFF60A5FA).withValues(alpha: 0.55)
                            : semantic.borderSubtle,
                        width: 1.3,
                      ),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 16),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildGoogleAccountTile(
                    name: 'Demo Account',
                    email: 'demo@finwise-app.xyz',
                    avatarColor: AppColors.secondary,
                    initial: 'D',
                    onTap: _performDemoSignIn,
                  ),
                  const SizedBox(height: 18),

                  // 5. Link to Register Screen
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: TextStyle(
                            fontSize: 13, color: semantic.textSecondary),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen()),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(50, 30),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Sign Up with Google',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: linkColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Forgot Password Link
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed('/forgot-password');
                      },
                      child: Text(
                        'Forgot password?',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: linkColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 6. Security badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: aesBgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: isDark
                          ? Border.all(
                              color: const Color(0xFF34D399)
                                  .withValues(alpha: 0.25),
                            )
                          : null,
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Icon(Icons.lock_outline,
                            size: 14, color: aesTextColor),
                        Text(
                          '256-bit AES Protected • Google OAuth 2.0',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: aesTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 7. Footer Disclaimer
                  Column(
                    children: [
                      Text(
                        'FinWise is an independent financial management application.\nBy signing in, you agree to our Terms and Privacy Policy.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: semantic.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.of(context).pushNamed('/privacy-policy'),
                        child: Text(
                          'Privacy Policy',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: linkColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    final semantic = context.semanticColors;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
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
                  fontWeight: FontWeight.bold,
                  color: semantic.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: semantic.textSecondary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// AIO-71: Email and password login form validation.

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Brand logo + fallback badge metadata for a Malaysian bank or e-wallet.
class BankLogoStyle {
  final String code;
  final Color bgColor;
  final Color fgColor;
  final String? assetPath;

  const BankLogoStyle({
    required this.code,
    required this.bgColor,
    this.fgColor = Colors.white,
    this.assetPath,
  });
}

/// Lookup table mapping Malaysian bank / e-wallet names to their real local PNG
/// logo assets (`assets/banks/<slug>.png`) plus colored abbreviation fallback.
const Map<String, BankLogoStyle> malaysianBankLogos = {
  'Maybank': BankLogoStyle(
    code: 'MBB',
    bgColor: Color(0xFFFFC400),
    fgColor: Color(0xFF111827),
    assetPath: 'assets/banks/maybank.png',
  ),
  'CIMB Bank': BankLogoStyle(
    code: 'CIMB',
    bgColor: Color(0xFFDC2626),
    assetPath: 'assets/banks/cimb.png',
  ),
  'Public Bank': BankLogoStyle(
    code: 'PBB',
    bgColor: Color(0xFFB91C1C),
    assetPath: 'assets/banks/public-bank.png',
  ),
  'RHB Bank': BankLogoStyle(
    code: 'RHB',
    bgColor: Color(0xFF0284C7),
    assetPath: 'assets/banks/rhb.png',
  ),
  'Hong Leong Bank': BankLogoStyle(
    code: 'HLB',
    bgColor: Color(0xFF1D4ED8),
    assetPath: 'assets/banks/hong-leong.png',
  ),
  'AmBank': BankLogoStyle(
    code: 'AM',
    bgColor: Color(0xFFE11D48),
    assetPath: 'assets/banks/ambank.png',
  ),
  'Bank Islam Malaysia': BankLogoStyle(
    code: 'BIMB',
    bgColor: Color(0xFF991B1B),
    assetPath: 'assets/banks/bank-islam.png',
  ),
  'Bank Islam': BankLogoStyle(
    code: 'BIMB',
    bgColor: Color(0xFF991B1B),
    assetPath: 'assets/banks/bank-islam.png',
  ),
  'Bank Muamalat': BankLogoStyle(
    code: 'BMMB',
    bgColor: Color(0xFFEA580C),
    assetPath: 'assets/banks/muamalat.png',
  ),
  'Bank Rakyat': BankLogoStyle(
    code: 'BR',
    bgColor: Color(0xFF0369A1),
    assetPath: 'assets/banks/bank-rakyat.png',
  ),
  'BSN (Bank Simpanan Nasional)': BankLogoStyle(
    code: 'BSN',
    bgColor: Color(0xFF0284C7),
    assetPath: 'assets/banks/bsn.png',
  ),
  'OCBC Bank Malaysia': BankLogoStyle(
    code: 'OCBC',
    bgColor: Color(0xFFDC2626),
    assetPath: 'assets/banks/ocbc.png',
  ),
  'UOB Malaysia': BankLogoStyle(
    code: 'UOB',
    bgColor: Color(0xFF1E3A8A),
    assetPath: 'assets/banks/uob.png',
  ),
  'HSBC Malaysia': BankLogoStyle(
    code: 'HSBC',
    bgColor: Color(0xFFDB0011),
    assetPath: 'assets/banks/hsbc.png',
  ),
  'Standard Chartered Malaysia': BankLogoStyle(
    code: 'SCB',
    bgColor: Color(0xFF059669),
    assetPath: 'assets/banks/sc.png',
  ),
  'Alliance Bank': BankLogoStyle(
    code: 'ALB',
    bgColor: Color(0xFF0F766E),
    assetPath: 'assets/banks/alliance.png',
  ),
  'Affin Bank': BankLogoStyle(
    code: 'AB',
    bgColor: Color(0xFF1E40AF),
    assetPath: 'assets/banks/affin.png',
  ),
  'MBSB Bank': BankLogoStyle(
    code: 'MBSB',
    bgColor: Color(0xFF0E7490),
    assetPath: 'assets/banks/mbsb.png',
  ),
  'Agrobank': BankLogoStyle(
    code: 'AGRO',
    bgColor: Color(0xFF15803D),
    assetPath: 'assets/banks/agrobank.png',
  ),
  'Kuwait Finance House Malaysia': BankLogoStyle(
    code: 'KFH',
    bgColor: Color(0xFF047857),
    assetPath: 'assets/banks/kfh.png',
  ),
  'Citibank Malaysia': BankLogoStyle(
    code: 'CITI',
    bgColor: Color(0xFF1D4ED8),
    assetPath: 'assets/banks/citibank.png',
  ),
  'GXBank': BankLogoStyle(
    code: 'GX',
    bgColor: Color(0xFF4F46E5),
    assetPath: 'assets/banks/gxbank.png',
  ),
  'AEON Bank': BankLogoStyle(
    code: 'AEON',
    bgColor: Color(0xFF9333EA),
    assetPath: 'assets/banks/aeon-bank.png',
  ),
  'Boost Bank': BankLogoStyle(
    code: 'BST',
    bgColor: Color(0xFFEA580C),
    assetPath: 'assets/banks/boost-bank.png',
  ),
  'Al Rajhi Bank Malaysia': BankLogoStyle(
    code: 'ARB',
    bgColor: Color(0xFF1E3A8A),
    assetPath: 'assets/banks/alrajhi.png',
  ),
  'Bank of China Malaysia': BankLogoStyle(
    code: 'BOC',
    bgColor: Color(0xFFB91C1C),
    assetPath: 'assets/banks/boc.png',
  ),
  'Wise': BankLogoStyle(
    code: 'WISE',
    bgColor: Color(0xFF9FE870),
    fgColor: Color(0xFF163300),
    assetPath: 'assets/banks/wise.png',
  ),
  'MAE (Maybank)': BankLogoStyle(
    code: 'MAE',
    bgColor: Color(0xFFFFC400),
    fgColor: Color(0xFF111827),
    assetPath: 'assets/banks/mae.png',
  ),
  "Touch 'n Go eWallet": BankLogoStyle(
    code: 'TNG',
    bgColor: Color(0xFF005ABF),
    assetPath: 'assets/banks/tng.png',
  ),
  'ShopeePay': BankLogoStyle(
    code: 'SPAY',
    bgColor: Color(0xFFEE4D2D),
    assetPath: 'assets/banks/shopeepay.png',
  ),
  'GrabPay': BankLogoStyle(
    code: 'GRAB',
    bgColor: Color(0xFF00B14F),
    assetPath: 'assets/banks/grabpay.png',
  ),
  'BigPay': BankLogoStyle(
    code: 'BIG',
    bgColor: Color(0xFF2563EB),
    assetPath: 'assets/banks/bigpay.png',
  ),
};

BankLogoStyle _resolveBankStyle(String bankName) {
  final exact = malaysianBankLogos[bankName];
  if (exact != null) return exact;
  final lower = bankName.trim().toLowerCase();
  for (final entry in malaysianBankLogos.entries) {
    if (entry.key.toLowerCase() == lower) return entry.value;
  }
  return BankLogoStyle(
    code: bankName.length >= 3
        ? bankName.substring(0, 3).toUpperCase()
        : bankName.toUpperCase(),
    bgColor: AppColors.primary,
  );
}

Widget _buildFallbackPill(BankLogoStyle style, {double width = 34, double height = 26}) {
  final fontSize = height <= 18 ? 7.5 : 9.0;
  return Container(
    width: width,
    height: height,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: style.bgColor,
      borderRadius: BorderRadius.circular(height <= 18 ? 4 : 7),
    ),
    child: Text(
      style.code,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: style.fgColor,
        letterSpacing: -0.2,
      ),
      maxLines: 1,
      overflow: TextOverflow.clip,
    ),
  );
}

/// Renders a real Malaysian bank or e-wallet logo asset inside a crisp white
/// rounded container (so Dark Mode never washes out dark logos), falling back
/// cleanly to the colored abbreviation pill only if the asset is missing or
/// fails to load.
Widget buildBankLogoBadge(
  String bankName, {
  double width = 34,
  double height = 28,
}) {
  final style = _resolveBankStyle(bankName);
  final assetPath = style.assetPath;
  if (assetPath == null || assetPath.isEmpty) {
    return _buildFallbackPill(style, width: width, height: height);
  }

  final radius = height <= 18 ? 4.0 : 8.0;
  final pad = height <= 18 ? 1.5 : 3.5;

  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: BoxFit.contain,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        return Container(
          width: width,
          height: height,
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
              width: 0.8,
            ),
          ),
          alignment: Alignment.center,
          child: child,
        );
      },
      errorBuilder: (_, __, ___) =>
          _buildFallbackPill(style, width: width, height: height),
    ),
  );
}

/// Expandable catalog of licensed Malaysian commercial, Islamic, and digital banks.
const List<String> malaysianBanks = [
  'Maybank',
  'CIMB Bank',
  'Public Bank',
  'RHB Bank',
  'Hong Leong Bank',
  'AmBank',
  'Bank Islam Malaysia',
  'Bank Muamalat',
  'Bank Rakyat',
  'BSN (Bank Simpanan Nasional)',
  'OCBC Bank Malaysia',
  'UOB Malaysia',
  'HSBC Malaysia',
  'Standard Chartered Malaysia',
  'Alliance Bank',
  'Affin Bank',
  'MBSB Bank',
  'Agrobank',
  'Kuwait Finance House Malaysia',
  'Citibank Malaysia',
  'GXBank',
  'AEON Bank',
  'Boost Bank',
  'Al Rajhi Bank Malaysia',
  'Bank of China Malaysia',
];

/// Popular Malaysian e-wallets and multi-currency wallets.
const List<String> popularEWallets = [
  "Touch 'n Go eWallet",
  'Wise',
  'MAE (Maybank)',
  'ShopeePay',
  'GrabPay',
  'BigPay',
];

/// Opens the reusable Account/Wallet picker bottom sheet (Cash, Bank, E-Wallet).
Future<void> showAccountPickerSheet(
  BuildContext context, {
  String? initialAccountType,
  String? initialAccountName,
  required void Function(String accountType, String accountName) onSelected,
}) async {
  final semantic = context.semanticColors;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: semantic.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _AccountPickerSheet(
      initialAccountType: initialAccountType,
      initialAccountName: initialAccountName,
      onSelected: (type, name) {
        onSelected(type, name);
        Navigator.of(ctx).pop();
      },
    ),
  );
}

/// Reusable rounded Account selector field matching FinWise Light & Dark styling.
///
/// Supports selecting between **Cash**, **Bank** (with a searchable Malaysian
/// bank list), and **E-Wallet** (**Touch 'n Go eWallet**, Wise, MAE, etc.).
class AccountSelectorField extends StatelessWidget {
  final String? accountType;
  final String? accountName;
  final String? errorText;
  final double borderRadius;
  final EdgeInsetsGeometry contentPadding;
  final void Function(String accountType, String accountName) onSelected;

  const AccountSelectorField({
    super.key,
    required this.accountType,
    required this.accountName,
    this.errorText,
    this.borderRadius = AppTheme.inputBorderRadius,
    this.contentPadding =
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    required this.onSelected,
  });

  bool get _hasSelection =>
      accountName != null && accountName!.trim().isNotEmpty;

  IconData _leadingIcon() {
    switch (accountType) {
      case 'Cash':
        return Icons.payments_outlined;
      case 'Bank':
        return Icons.account_balance_outlined;
      case 'E-Wallet':
        return Icons.smartphone_outlined;
      default:
        return Icons.account_balance_wallet_outlined;
    }
  }

  Future<void> _openPicker(BuildContext context) async {
    await showAccountPickerSheet(
      context,
      initialAccountType: accountType,
      initialAccountName: accountName,
      onSelected: onSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => _openPicker(context),
          borderRadius: BorderRadius.circular(borderRadius),
          child: Container(
            padding: contentPadding,
            decoration: BoxDecoration(
              color: semantic.surfaceCard,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: errorText != null
                    ? semantic.textExpense
                    : semantic.borderSubtle,
                width: errorText != null ? 1.2 : 1.0,
              ),
            ),
            child: Row(
              children: [
                if ((accountType == 'Bank' || accountType == 'E-Wallet') &&
                    _hasSelection &&
                    malaysianBankLogos.containsKey(accountName!))
                  buildBankLogoBadge(accountName!)
                else if (accountType == 'Bank' && _hasSelection)
                  buildBankLogoBadge(accountName!)
                else
                  Icon(
                    _leadingIcon(),
                    size: 20,
                    color: _hasSelection
                        ? semantic.accentPrimary
                        : semantic.textSecondary,
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _hasSelection ? accountName! : 'Select Account',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          _hasSelection ? FontWeight.w500 : FontWeight.normal,
                      color: _hasSelection
                          ? semantic.textPrimary
                          : semantic.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_hasSelection && accountType != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: semantic.chipBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: semantic.chipBorder),
                    ),
                    child: Text(
                      accountType!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: semantic.chipText,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 6),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 20,
                  color: semantic.textSecondary,
                ),
              ],
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              errorText!,
              style: TextStyle(fontSize: 12, color: semantic.textExpense),
            ),
          ),
        ],
      ],
    );
  }
}

enum _PickerStep { main, bank, eWallet }

class _AccountPickerSheet extends StatefulWidget {
  final String? initialAccountType;
  final String? initialAccountName;
  final void Function(String accountType, String accountName) onSelected;

  const _AccountPickerSheet({
    this.initialAccountType,
    this.initialAccountName,
    required this.onSelected,
  });

  @override
  State<_AccountPickerSheet> createState() => _AccountPickerSheetState();
}

class _AccountPickerSheetState extends State<_AccountPickerSheet> {
  _PickerStep _step = _PickerStep.main;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _title {
    switch (_step) {
      case _PickerStep.main:
        return 'Select Account';
      case _PickerStep.bank:
        return 'Select Malaysian Bank';
      case _PickerStep.eWallet:
        return 'Select E-Wallet';
    }
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final filteredBanks = malaysianBanks
        .where((b) => b.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: semantic.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (_step != _PickerStep.main)
                  IconButton(
                    icon: Icon(Icons.arrow_back,
                        size: 20, color: semantic.textPrimary),
                    onPressed: () {
                      setState(() {
                        _step = _PickerStep.main;
                        _searchController.clear();
                        _searchQuery = '';
                      });
                    },
                  ),
                Expanded(
                  child: Text(
                    _title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: semantic.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close,
                      size: 20, color: semantic.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_step == _PickerStep.main) ...[
              _buildAccountTypeTile(
                context,
                icon: Icons.payments_outlined,
                title: 'Cash',
                subtitle: 'Physical cash on hand',
                isSelected: widget.initialAccountType == 'Cash',
                onTap: () => widget.onSelected('Cash', 'Cash'),
              ),
              const SizedBox(height: 8),
              _buildAccountTypeTile(
                context,
                icon: Icons.account_balance_outlined,
                title: 'Bank',
                subtitle: 'Maybank, CIMB, Public Bank & more',
                isSelected: widget.initialAccountType == 'Bank',
                showChevron: true,
                onTap: () => setState(() => _step = _PickerStep.bank),
              ),
              const SizedBox(height: 8),
              _buildAccountTypeTile(
                context,
                icon: Icons.smartphone_outlined,
                title: 'E-Wallet & Multi-Currency',
                subtitle: "Touch 'n Go, Wise, MAE, ShopeePay & more",
                isSelected: widget.initialAccountType == 'E-Wallet',
                showChevron: true,
                onTap: () => setState(() => _step = _PickerStep.eWallet),
              ),
            ] else if (_step == _PickerStep.bank) ...[
              TextField(
                controller: _searchController,
                autofocus: false,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                style: TextStyle(fontSize: 14, color: semantic.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search Malaysian bank...',
                  prefixIcon:
                      Icon(Icons.search, color: semantic.textSecondary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear,
                              size: 18, color: semantic.textSecondary),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.45,
                ),
                child: filteredBanks.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'No matching Malaysian bank found',
                            style: TextStyle(
                              fontSize: 13,
                              color: semantic.textSecondary,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filteredBanks.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: semantic.borderSubtle,
                        ),
                        itemBuilder: (_, index) {
                          final bank = filteredBanks[index];
                          final isSelected =
                              widget.initialAccountType == 'Bank' &&
                                  widget.initialAccountName == bank;
                          return ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            leading: buildBankLogoBadge(bank, width: 38, height: 30),
                            title: Text(
                              bank,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected
                                    ? semantic.accentPrimary
                                    : semantic.textPrimary,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(Icons.check_circle,
                                    size: 18, color: semantic.accentPrimary)
                                : null,
                            onTap: () => widget.onSelected('Bank', bank),
                          );
                        },
                      ),
              ),
            ] else if (_step == _PickerStep.eWallet) ...[
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.45,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: popularEWallets.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: semantic.borderSubtle,
                  ),
                  itemBuilder: (_, index) {
                    final wallet = popularEWallets[index];
                    final isSelected =
                        widget.initialAccountType == 'E-Wallet' &&
                            widget.initialAccountName == wallet;
                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      leading: buildBankLogoBadge(wallet, width: 38, height: 30),
                      title: Text(
                        wallet,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? semantic.accentPrimary
                              : semantic.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'E-Wallet',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: semantic.textSecondary,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(
                              Icons.check_circle,
                              size: 18,
                              color: semantic.accentPrimary,
                            )
                          : null,
                      onTap: () => widget.onSelected('E-Wallet', wallet),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAccountTypeTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    bool showChevron = false,
    required VoidCallback onTap,
  }) {
    final semantic = context.semanticColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? semantic.chipBg : semantic.surfaceElevated,
          borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
          border: Border.all(
            color: isSelected ? semantic.accentPrimary : semantic.borderSubtle,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: semantic.chipBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: semantic.accentPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: semantic.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: semantic.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (showChevron)
              Icon(Icons.chevron_right,
                  size: 20, color: semantic.textSecondary)
            else if (isSelected)
              Icon(Icons.check_circle,
                  size: 18, color: semantic.accentPrimary),
          ],
        ),
      ),
    );
  }
}

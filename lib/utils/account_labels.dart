const List<String> eWalletProviders = [
  "Touch 'n Go eWallet",
  'GrabPay',
  'ShopeePay',
  'Boost',
  'Setel',
  'BigPay',
  'MAE',
  'Wise',
];

String displayAccountType(String? value) {
  final label = (value ?? '').trim();
  final normalized = label.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  if (const {
    'tng',
    'tngewallet',
    'ewallet',
    'touchngoewallet',
    'tngtouchngoewallet',
  }.contains(normalized)) {
    return 'E-Wallet';
  }
  return label;
}

String displayAccountName(String? value) {
  final label = (value ?? '').trim();
  final normalized = label.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  if (normalized == 'maebymaybank2u') return 'MAE';
  if (const {
    'tng',
    'tngewallet',
    'touchngoewallet',
    'tngtouchngoewallet',
  }.contains(normalized)) {
    return "Touch 'n Go eWallet";
  }
  return label;
}

bool isEWalletAccountType(String? value) =>
    displayAccountType(value) == 'E-Wallet';

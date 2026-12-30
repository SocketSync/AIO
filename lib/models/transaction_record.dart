import 'dart:convert';

/// Direction of a financial transaction in FinWise (AIO-77).
enum TransactionType {
  income,
  expense,
}

/// Domain model representing a categorized income or expense transaction,
/// including Supabase/JSON serialization and itemized receipt data (AIO-77).
class TransactionRecord {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final String? accountType;
  final String? accountName;
  final DateTime date;
  final String? notes;
  final List<Map<String, dynamic>> receiptItems;
  final DateTime createdAt;
  final DateTime updatedAt;

  TransactionRecord({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    this.accountType,
    this.accountName,
    required this.date,
    this.notes,
    this.receiptItems = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool get isExpense => type == TransactionType.expense;
  bool get isIncome => type == TransactionType.income;
  bool get hasReceiptItems => receiptItems.isNotEmpty;

  /// Returns true only for liquid cash accounts (Cash, Bank, E-Wallet) and
  /// liquid ledger entries — strictly excludes Investing / Moomoo holdings.
  bool get isLiquidLedgerTransaction {
    final cat = categoryId.toLowerCase().trim();
    if (cat == 'investments') return false;
    final accType = (accountType ?? '').toLowerCase().trim();
    if (accType == 'investment' ||
        accType == 'investing' ||
        accType == 'brokerage' ||
        accType == 'stock' ||
        accType == 'stocks' ||
        accType == 'moomoo' ||
        accType == 'portfolio') {
      return false;
    }
    final accName = (accountName ?? '').toLowerCase().trim();
    if (accName.contains('moomoo') ||
        accName.contains('rakuten trade') ||
        accName.contains('ibkr') ||
        accName.contains('interactive brokers') ||
        accName.contains('investment portfolio')) {
      return false;
    }
    return true;
  }

  TransactionRecord copyWith({
    String? id,
    String? userId,
    String? title,
    double? amount,
    TransactionType? type,
    String? categoryId,
    String? accountType,
    String? accountName,
    DateTime? date,
    String? notes,
    List<Map<String, dynamic>>? receiptItems,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearNotes = false,
    bool clearAccount = false,
  }) {
    return TransactionRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      accountType: clearAccount ? null : (accountType ?? this.accountType),
      accountName: clearAccount ? null : (accountName ?? this.accountName),
      date: date ?? this.date,
      notes: clearNotes ? null : (notes ?? this.notes),
      receiptItems: receiptItems ?? this.receiptItems,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'amount': amount,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'category_id': categoryId,
      'account_type': accountType,
      'account_name': accountName,
      'date': date.toIso8601String(),
      'notes': notes,
      'receipt_items': receiptItems,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toSupabaseMap() {
    final map = <String, dynamic>{
      'user_id': userId,
      'title': title,
      'amount': amount,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'category_id': categoryId,
      if (accountType != null) 'account_type': accountType,
      if (accountName != null) 'account_name': accountName,
      'transaction_date': date.toIso8601String(),
      'notes': notes,
      'receipt_items': receiptItems,
    };
    // Include valid UUIDs if already assigned
    if (id.isNotEmpty && !id.startsWith('mock_')) {
      map['id'] = id;
    }
    return map;
  }

  static final RegExp _fwAccExtractRegex = RegExp(r'\n?\[\[fw_acc:(\{[^\]]*\})\]\]');
  static final RegExp _fwAccStripRegex = RegExp(r'\n?\[\[fw_acc:.*?\]\]', dotAll: true);

  /// Strips Web account metadata tags (`[[fw_acc:{...}]]`) encoded inside text fields.
  static String stripAccountTag(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return raw.replaceAll(_fwAccStripRegex, '').trim();
  }

  /// Extracts account name/type metadata embedded as `[[fw_acc:{...}]]` inside notes.
  static ({String? name, String? type}) extractAccountFromNotes(String? raw) {
    if (raw == null || raw.isEmpty) return (name: null, type: null);
    final match = _fwAccExtractRegex.firstMatch(raw);
    if (match == null) return (name: null, type: null);
    final payload = match.group(1);
    if (payload == null || payload.isEmpty) return (name: null, type: null);
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        final name = (decoded['name'] ?? decoded['account_name'] ?? '').toString().trim();
        final type = (decoded['type'] ?? decoded['account_type'] ?? '').toString().trim();
        return (
          name: name.isEmpty ? null : name,
          type: type.isEmpty ? null : type,
        );
      }
    } catch (_) {
      // Ignore malformed tag JSON.
    }
    return (name: null, type: null);
  }

  /// AIO-104: Formats structured receipt line-item maps into human-readable details text.
  static String formatReceiptItemsToDetails(List<Map<String, dynamic>> items) {
    if (items.isEmpty) return '';
    return items
        .map((it) {
          final qty = (it['quantity'] as num?)?.toInt() ?? 1;
          final name = stripAccountTag((it['item_name'] ?? it['name'] ?? '').toString());
          return name.isEmpty ? '' : '${qty < 1 ? 1 : qty}x $name';
        })
        .where((s) => s.isNotEmpty)
        .join('\n');
  }

  /// AIO-104: Parses multi-line receipt details text into structured line-item maps.
  static List<Map<String, dynamic>> parseDetailsText(
    String? text, {
    String category = 'General',
    List<Map<String, dynamic>>? existingItems,
  }) {
    final raw = stripAccountTag(text);
    if (raw.isEmpty) return const [];
    final existingByName = <String, Map<String, dynamic>>{};
    if (existingItems != null) {
      for (final item in existingItems) {
        final key =
            (item['item_name'] ?? item['name'] ?? '').toString().trim().toLowerCase();
        if (key.isNotEmpty) existingByName[key] = item;
      }
    }
    var lines = raw
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.length == 1 &&
        lines.first.contains(',') &&
        RegExp(r'\b\d+\s*[x×]\s*', caseSensitive: false).hasMatch(lines.first)) {
      lines = lines.first
          .split(',')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
    }
    final qtyRegex = RegExp(r'^(\d+)\s*[x×]\s+(.+)$', caseSensitive: false);
    final parsed = <Map<String, dynamic>>[];
    for (final line in lines) {
      final clean = line.replaceFirst(RegExp(r'^[-*•]\s*'), '').trim();
      if (clean.isEmpty) continue;
      int qty = 1;
      String name = clean;
      final match = qtyRegex.firstMatch(clean);
      if (match != null) {
        qty = int.tryParse(match.group(1) ?? '1') ?? 1;
        name = (match.group(2) ?? '').trim();
      }
      if (name.isEmpty) continue;
      final prev = existingByName[name.toLowerCase()];
      final prevPrice = prev != null
          ? ((prev['price'] as num?)?.toDouble() ??
              double.tryParse((prev['price'] ?? '0').toString()) ??
              0.0)
          : 0.0;
      final prevCat = prev != null
          ? (prev['category'] ?? '').toString().trim()
          : '';
      parsed.add({
        'item_name': name.length > 120 ? name.substring(0, 120) : name,
        'price': prevPrice >= 0 ? prevPrice : 0.0,
        'quantity': qty < 1 ? 1 : (qty > 999 ? 999 : qty),
        'category': prevCat.isNotEmpty
            ? prevCat
            : (category.isEmpty ? 'General' : category),
      });
    }
    return parsed.take(40).toList();
  }

  static List<Map<String, dynamic>> _parseReceiptItems(dynamic raw) {
    if (raw is! List) return const [];
    final parsed = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is Map) {
        final name = stripAccountTag((item['item_name'] ?? item['name'] ?? '').toString());
        if (name.isEmpty) continue;
        final price = (item['price'] as num?)?.toDouble() ??
            double.tryParse((item['price'] ?? '0').toString()) ??
            0.0;
        final qty = (item['quantity'] as num?)?.toInt() ??
            int.tryParse((item['quantity'] ?? '1').toString()) ??
            1;
        final cat = (item['category'] ?? 'General').toString().trim();
        parsed.add({
          'item_name': name,
          'price': price < 0 ? 0.0 : price,
          'quantity': qty < 1 ? 1 : qty,
          'category': cat.isEmpty ? 'General' : cat,
        });
      }
    }
    return parsed;
  }

  factory TransactionRecord.fromJson(Map<String, dynamic> json) {
    final rawNotes = json['notes'] as String?;
    final extractedAccount = extractAccountFromNotes(rawNotes);
    final cleanedNotes = stripAccountTag(rawNotes);
    final rawTitle = (json['title'] ?? '').toString();
    final strippedTitle = stripAccountTag(rawTitle);
    final cleanTitle = strippedTitle.isNotEmpty ? strippedTitle : rawTitle.trim();
    final rawAccountName = (json['account_name'] as String?)?.trim();
    final rawAccountType = (json['account_type'] as String?)?.trim();

    var items = _parseReceiptItems(json['receipt_items']);
    if (items.isEmpty && cleanedNotes.isNotEmpty) {
      items = parseDetailsText(
        cleanedNotes,
        category: (json['category'] ?? 'General').toString(),
      );
    }
    return TransactionRecord(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? 'default_user').toString(),
      title: cleanTitle,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      type: (json['type'] == 'income')
          ? TransactionType.income
          : TransactionType.expense,
      categoryId: (json['category_id'] ?? 'other').toString(),
      accountType: (rawAccountType != null && rawAccountType.isNotEmpty)
          ? rawAccountType
          : extractedAccount.type,
      accountName: (rawAccountName != null && rawAccountName.isNotEmpty)
          ? rawAccountName
          : extractedAccount.name,
      date: json['transaction_date'] != null
          ? DateTime.parse(json['transaction_date'] as String)
          : (json['date'] != null
              ? DateTime.parse(json['date'] as String)
              : DateTime.now()),
      notes: cleanedNotes.isEmpty ? null : cleanedNotes,
      receiptItems: items,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }
}

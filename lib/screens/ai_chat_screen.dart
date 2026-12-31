import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/savings_goal.dart';
import '../models/transaction_record.dart';
import '../providers/finwise_extensions_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../utils/api_http_client.dart';
import '../widgets/responsive_page_container.dart';

class _ChatMessage {
  final String role; // 'user' | 'assistant'
  final String text;
  final String? engine;
  final DateTime timestamp;

  const _ChatMessage({
    required this.role,
    required this.text,
    this.engine,
    required this.timestamp,
  });
}

/// Ask FinWise multilingual conversational AI advisor backed by `/api/ai-chat`
/// with live ledger context matching the exact server schema and lean token usage.
class AiChatScreen extends StatefulWidget {
  final String? initialPrompt;

  const AiChatScreen({super.key, this.initialPrompt});

  /// Builds the exact `financialContext` payload expected by `api/ai-chat.js`.
  static Map<String, dynamic> buildFinancialContext({
    required List<TransactionRecord> transactions,
    List<SavingsGoal> goals = const [],
    FinWiseExtensionsProvider? extProvider,
    double monthlyBudget = 2500.0,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final monthTxs = transactions
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .toList();

    double allTimeIncome = 0;
    double allTimeExpenses = 0;
    final accountBalancesMap = <String, Map<String, dynamic>>{};

    for (final tx in transactions) {
      final effective = (tx.isExpense && extProvider != null)
          ? extProvider.effectiveExpenseAmount(tx)
          : tx.amount;
      if (tx.isIncome) {
        allTimeIncome += tx.amount;
      } else {
        allTimeExpenses += effective;
      }
      final accName = (tx.accountName ?? '').trim().isNotEmpty
          ? tx.accountName!.trim()
          : 'Cash';
      final accType = (tx.accountType ?? '').trim().isNotEmpty
          ? tx.accountType!.trim()
          : 'Cash';
      final entry = accountBalancesMap.putIfAbsent(
        accName,
        () => <String, dynamic>{
          'account': accName,
          'type': accType,
          'balance': 0.0,
        },
      );
      entry['balance'] = (entry['balance'] as double) +
          (tx.isIncome ? tx.amount : -effective);
    }

    double spentThisMonth = 0;
    final categoryMap = <String, double>{};
    for (final tx in monthTxs) {
      if (!tx.isExpense) continue;
      final effective = extProvider != null
          ? extProvider.effectiveExpenseAmount(tx)
          : tx.amount;
      spentThisMonth += effective;
      final catName = CategoryItem.getById(tx.categoryId).name;
      categoryMap[catName] = (categoryMap[catName] ?? 0) + effective;
    }

    final sortedCategories = categoryMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final categoryBreakdown = sortedCategories
        .take(6)
        .map(
          (e) => <String, dynamic>{
            'category': e.key,
            'amount': double.parse(e.value.toStringAsFixed(2)),
          },
        )
        .toList();

    final accountBalances = accountBalancesMap.values
        .map(
          (a) => <String, dynamic>{
            'account': a['account'],
            'type': a['type'],
            'balance': double.parse((a['balance'] as double).toStringAsFixed(2)),
          },
        )
        .take(6)
        .toList();

    final savingsGoals = goals
        .take(4)
        .map(
          (g) => <String, dynamic>{
            'name': g.goalName,
            'saved': double.parse(g.currentSavedAmount.toStringAsFixed(2)),
            'target': double.parse(g.targetAmount.toStringAsFixed(2)),
          },
        )
        .toList();

    final sortedRecent = List<TransactionRecord>.from(transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    final recentTransactions = sortedRecent
        .take(5)
        .map(
          (t) => <String, dynamic>{
            'date': DateFormat('yyyy-MM-dd').format(t.date),
            'description': t.title,
            'category': CategoryItem.getById(t.categoryId).name,
            'account': (t.accountName ?? '').trim().isNotEmpty
                ? t.accountName!.trim()
                : 'Cash',
            'amount': double.parse(
              ((t.isExpense && extProvider != null)
                      ? extProvider.effectiveExpenseAmount(t)
                      : t.amount)
                  .toStringAsFixed(2),
            ),
            'type': t.isIncome ? 'income' : 'expense',
          },
        )
        .toList();

    final availableBalance = allTimeIncome - allTimeExpenses;
    final remainingBudget = monthlyBudget - spentThisMonth;

    return <String, dynamic>{
      'currency': 'RM',
      'currentDateMYT': DateFormat('yyyy-MM-dd').format(now),
      'periodLabel': DateFormat('MMM yyyy').format(now),
      'availableBalance': double.parse(availableBalance.toStringAsFixed(2)),
      'monthlyBudget': double.parse(monthlyBudget.toStringAsFixed(2)),
      'spentThisMonth': double.parse(spentThisMonth.toStringAsFixed(2)),
      'remainingBudget': double.parse(remainingBudget.toStringAsFixed(2)),
      'categoryBreakdown': categoryBreakdown,
      'accountBalances': accountBalances,
      'savingsGoals': savingsGoals,
      'recentTransactions': recentTransactions,
    };
  }

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _isSending = false;

  static const String _greetingText =
      'Hi! I am Ask FinWise. Ask me about your spending, budget, trips, savings goals, or affordability in English, 中文, or Bahasa Melayu.';

  static const List<String> _quickPrompts = [
    'How much can I spend today?',
    '我这个月还可以花多少钱？',
    'Berapa baki bajet saya bulan ini?',
    'Analyze my top spending category',
    'How are my savings goals progressing?',
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(
      _ChatMessage(
        role: 'assistant',
        engine: 'FinWise AI',
        text: _greetingText,
        timestamp: DateTime.now(),
      ),
    );
    final initPrompt = widget.initialPrompt?.trim();
    if (initPrompt != null && initPrompt.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sendMessage(initPrompt);
      });
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  T? _maybeRead<T>() {
    try {
      return Provider.of<T>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Map<String, dynamic> _buildFinancialContext() {
    final txProvider = _maybeRead<TransactionProvider>();
    final goalProvider = _maybeRead<SavingsGoalProvider>();
    final extProvider = _maybeRead<FinWiseExtensionsProvider>();
    final profileProvider = _maybeRead<ProfileProvider>();

    final budgetVal = profileProvider?.monthlyBudget;
    final monthlyBudget = (budgetVal != null && budgetVal > 0) ? budgetVal : 2500.0;

    return AiChatScreen.buildFinancialContext(
      transactions: txProvider?.transactions ?? const [],
      goals: goalProvider?.goals ?? const [],
      extProvider: extProvider,
      monthlyBudget: monthlyBudget,
    );
  }

  String _buildOfflineFallback(String userText, Map<String, dynamic> ctx, {String? reason}) {
    final lower = userText.toLowerCase();
    final balance = (ctx['availableBalance'] as num?)?.toDouble() ?? 0.0;
    final spent = (ctx['spentThisMonth'] as num?)?.toDouble() ?? 0.0;
    final remaining = (ctx['remainingBudget'] as num?)?.toDouble() ?? 0.0;
    final cats = (ctx['categoryBreakdown'] as List?) ?? const [];
    String topCat = 'None yet';
    double topAmt = 0;
    if (cats.isNotEmpty && cats.first is Map) {
      topCat = (cats.first['category'] ?? 'None yet').toString();
      topAmt = (cats.first['amount'] as num?)?.toDouble() ?? 0.0;
    }
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final isChinese = RegExp(r'[\u4E00-\u9FFF]').hasMatch(userText);
    final isMalay = RegExp(r'\b(saya|boleh|berapa|baki|bajet|belanja|bulan)\b').hasMatch(lower);
    final prefix = (reason != null && reason.isNotEmpty) ? '$reason\n\n' : '';

    if (isChinese) {
      return '$prefix（离线估算）本月已支出 ${fmt.format(spent)}，剩余预算 ${fmt.format(remaining)}，账户净余额 ${fmt.format(balance)}。最大支出分类：「$topCat」（${fmt.format(topAmt)}）。';
    }
    if (isMalay) {
      return '$prefix(Mod luar talian) Belanja bulan ini ${fmt.format(spent)}, baki bajet ${fmt.format(remaining)}, baki akaun ${fmt.format(balance)}. Kategori tertinggi: "$topCat" (${fmt.format(topAmt)}).';
    }
    return '$prefix(Offline Advisor) This month spent ${fmt.format(spent)}, remaining budget ${fmt.format(remaining)}, available balance ${fmt.format(balance)}. Top category: $topCat (${fmt.format(topAmt)}).';
  }

  List<Map<String, String>> _buildOutgoingHistory() {
    final trimmed = _messages
        .where((m) => m.text != _greetingText && m.text != 'Chat cleared! How can I help with your budget or expenses today?')
        .map((m) => {'role': m.role, 'text': m.text})
        .toList();
    final sliced = trimmed.length > 6 ? trimmed.sublist(trimmed.length - 6) : trimmed;
    while (sliced.isNotEmpty && sliced.first['role'] != 'user') {
      sliced.removeAt(0);
    }
    return sliced;
  }

  Future<void> _sendMessage([String? overrideText]) async {
    final text = (overrideText ?? _inputController.text).trim();
    if (text.isEmpty || _isSending) return;

    setState(() {
      _messages.add(
        _ChatMessage(role: 'user', text: text, timestamp: DateTime.now()),
      );
      _isSending = true;
      if (overrideText == null) _inputController.clear();
    });
    _scrollToBottom();

    final ctx = _buildFinancialContext();
    final payloadMessages = _buildOutgoingHistory();
    final client = createApiHttpClient();

    String replyText;
    String engineLabel;
    try {
      final uri = Uri.parse('${SupabaseService.apiBaseUrl}/api/ai-chat');
      final response = await client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'messages': payloadMessages,
              'financialContext': ctx,
            }),
          )
          .timeout(const Duration(seconds: 22));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map &&
            decoded['success'] == true &&
            (decoded['reply'] ?? '').toString().trim().isNotEmpty) {
          replyText = decoded['reply'].toString().trim();
          engineLabel = (decoded['cached'] == true)
              ? '${decoded['engine'] ?? 'Gemini AI'} · Cached'
              : (decoded['engine'] ?? 'Gemini AI').toString();
        } else {
          replyText = _buildOfflineFallback(text, ctx);
          engineLabel = 'Offline Advisor';
        }
      } else {
        String? serverMsg;
        try {
          final errJson = jsonDecode(response.body);
          if (errJson is Map && (errJson['message'] ?? '').toString().trim().isNotEmpty) {
            serverMsg = errJson['message'].toString().trim();
          }
        } catch (_) {}
        replyText = _buildOfflineFallback(text, ctx, reason: serverMsg);
        engineLabel = response.statusCode == 429 ? 'Rate Limited · Fallback' : 'Offline Advisor';
      }
    } catch (_) {
      replyText = _buildOfflineFallback(text, ctx);
      engineLabel = 'Offline Advisor';
    } finally {
      client.close();
    }

    if (!mounted) return;
    setState(() {
      _messages.add(
        _ChatMessage(
          role: 'assistant',
          text: replyText,
          engine: engineLabel,
          timestamp: DateTime.now(),
        ),
      );
      _isSending = false;
    });
    _scrollToBottom();
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _messages.add(
        _ChatMessage(
          role: 'assistant',
          engine: 'FinWise AI',
          text: 'Chat cleared! How can I help with your budget or expenses today?',
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text('Ask FinWise AI', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            onPressed: _clearChat,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Quick Prompt Chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                scrollDirection: Axis.horizontal,
                itemCount: _quickPrompts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final prompt = _quickPrompts[index];
                  return ActionChip(
                    label: Text(prompt, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                    onPressed: _isSending ? null : () => _sendMessage(prompt),
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  );
                },
              ),
            ),
            const Divider(height: 1),

            // Message List
            Expanded(
              child: ResponsivePageContainer(
                child: ListView.builder(
                  controller: _scrollController,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  itemCount: _messages.length + (_isSending ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 10),
                              Text('Thinking...', style: TextStyle(fontSize: 12.5)),
                            ],
                          ),
                        ),
                      );
                    }
                    final msg = _messages[index];
                    final isUser = msg.role == 'user';
                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 460),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isUser
                              ? AppColors.primary
                              : (isDark ? const Color(0xFF1E293B) : AppColors.surfaceContainerLowest),
                          borderRadius: BorderRadius.circular(16).copyWith(
                            bottomRight: isUser ? const Radius.circular(4) : null,
                            bottomLeft: !isUser ? const Radius.circular(4) : null,
                          ),
                          border: isUser ? null : Border.all(color: isDark ? const Color(0xFF334155) : AppColors.borderNeutral),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!isUser && msg.engine != null) ...[
                              Container(
                                margin: const EdgeInsets.only(bottom: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  msg.engine!,
                                  style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                                ),
                              ),
                            ],
                            SelectableText(
                              msg.text,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.4,
                                color: isUser ? Colors.white : (isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('HH:mm').format(msg.timestamp),
                              style: TextStyle(
                                fontSize: 9.5,
                                color: isUser ? Colors.white70 : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Composer Bar
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : Colors.white,
                border: Border(top: BorderSide(color: isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral)),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: const InputDecoration(
                            hintText: 'Ask about budget, trips, savings (EN / 中文 / BM)...',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _isSending ? null : () => _sendMessage(),
                        icon: const Icon(Icons.send_rounded, size: 19),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../providers/finwise_extensions_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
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
/// with live ledger context and deterministic offline fallback.
class AiChatScreen extends StatefulWidget {
  final String? initialPrompt;

  const AiChatScreen({super.key, this.initialPrompt});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _isSending = false;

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
        text:
            'Hi! I am Ask FinWise. Ask me about your spending, budget, trips, savings goals, or affordability in English, 中文, or Bahasa Melayu.',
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

    final txs = txProvider?.transactions ?? const [];
    final now = DateTime.now();
    final monthTxs = txs.where((t) => t.date.year == now.year && t.date.month == now.month).toList();
    double income = 0;
    double expenses = 0;
    final categoryTotals = <String, double>{};
    for (final tx in monthTxs) {
      final effective = (tx.isExpense && extProvider != null)
          ? extProvider.effectiveExpenseAmount(tx)
          : tx.amount;
      if (tx.isIncome) {
        income += tx.amount;
      } else {
        expenses += effective;
        final catName = CategoryItem.getById(tx.categoryId).name;
        categoryTotals[catName] = (categoryTotals[catName] ?? 0) + effective;
      }
    }

    final goals = (goalProvider?.goals ?? const []).map((g) {
      return {
        'name': g.goalName,
        'saved': g.currentSavedAmount,
        'target': g.targetAmount,
        'completionPercent': g.completionPercentage,
      };
    }).toList();

    final trips = (extProvider?.trips ?? const []).map((tr) {
      final stats = extProvider!.computeTripStats(tr.id, txs);
      return {
        'name': tr.name,
        'totalSpent': stats.total,
        'budget': tr.budget,
      };
    }).toList();

    return {
      'currency': 'RM',
      'month': DateFormat('yyyy-MM').format(now),
      'totalIncome': double.parse(income.toStringAsFixed(2)),
      'totalExpenses': double.parse(expenses.toStringAsFixed(2)),
      'netBalance': double.parse((income - expenses).toStringAsFixed(2)),
      'categoryBreakdown': categoryTotals,
      'savingsGoals': goals,
      'tripGroups': trips,
      'recentTransactions': monthTxs.take(15).map((t) {
        return {
          'title': t.title,
          'amount': (t.isExpense && extProvider != null)
              ? extProvider.effectiveExpenseAmount(t)
              : t.amount,
          'type': t.isIncome ? 'income' : 'expense',
          'category': CategoryItem.getById(t.categoryId).name,
          'date': DateFormat('yyyy-MM-dd').format(t.date),
        };
      }).toList(),
    };
  }

  String _buildOfflineFallback(String userText, Map<String, dynamic> ctx) {
    final lower = userText.toLowerCase();
    final income = (ctx['totalIncome'] as num?)?.toDouble() ?? 0.0;
    final expenses = (ctx['totalExpenses'] as num?)?.toDouble() ?? 0.0;
    final balance = income - expenses;
    final breakdown = (ctx['categoryBreakdown'] as Map<String, double>?) ?? const {};
    String topCat = 'None yet';
    double topAmt = 0;
    breakdown.forEach((k, v) {
      if (v > topAmt) {
        topAmt = v;
        topCat = k;
      }
    });
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final isChinese = RegExp(r'[\u4E00-\u9FFF]').hasMatch(userText);
    final isMalay = RegExp(r'\b(saya|boleh|berapa|baki|bajet|belanja|bulan)\b').hasMatch(lower);

    if (isChinese) {
      return '（离线估算）本月收入 ${fmt.format(income)}，净支出 ${fmt.format(expenses)}，当前结余 ${fmt.format(balance)}。最大支出分类是「$topCat」（${fmt.format(topAmt)}）。连接线上 API 后可获得完整 Gemini 对话建议。';
    }
    if (isMalay) {
      return '(Mod luar talian) Pendapatan bulan ini ${fmt.format(income)}, perbelanjaan bersih ${fmt.format(expenses)}, baki ${fmt.format(balance)}. Kategori tertinggi ialah "$topCat" (${fmt.format(topAmt)}).';
    }
    return '(Offline Advisor) This month: Income ${fmt.format(income)}, Net Expenses ${fmt.format(expenses)}, Net Balance ${fmt.format(balance)}. Top spending category: $topCat (${fmt.format(topAmt)}). Connect to the FinWise API for live Gemini advice.';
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
    final payloadMessages = _messages
        .where((m) => m.role == 'user' || m.role == 'assistant')
        .map((m) => {'role': m.role, 'text': m.text})
        .toList();

    String replyText;
    String engineLabel;
    try {
      final uri = Uri.parse('${SupabaseService.apiBaseUrl}/api/ai-chat');
      final response = await http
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
        if (decoded is Map && decoded['success'] == true && (decoded['reply'] ?? '').toString().trim().isNotEmpty) {
          replyText = decoded['reply'].toString().trim();
          engineLabel = (decoded['engine'] ?? 'Gemini AI').toString();
        } else {
          replyText = _buildOfflineFallback(text, ctx);
          engineLabel = 'Offline Advisor';
        }
      } else {
        replyText = _buildOfflineFallback(text, ctx);
        engineLabel = 'Offline Advisor';
      }
    } catch (_) {
      replyText = _buildOfflineFallback(text, ctx);
      engineLabel = 'Offline Advisor';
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

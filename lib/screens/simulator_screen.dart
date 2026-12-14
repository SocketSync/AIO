import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/savings_goal.dart';
import '../models/subscription_sandbox.dart';
import '../providers/currency_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/responsive_page_container.dart';

class SimulatorScreen extends StatefulWidget {
  const SimulatorScreen({super.key});

  @override
  State<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends State<SimulatorScreen> {
  // Simulator State
  double _savingsPct = 25.0;
  double _diningCutPct = 20.0;
  double _monthlyContribution = 250.0;
  String? _selectedGoalId;
  List<SimulatedSubscription> _subscriptions =
      SubscriptionSandboxCalculator.defaultSubscriptions();
  int _customSubCounter = 1;
  String? _customError;
  final TextEditingController _customNameCtrl = TextEditingController();
  final TextEditingController _customValCtrl = TextEditingController();

  bool _isSavingPlan = false;

  @override
  void dispose() {
    _customNameCtrl.dispose();
    _customValCtrl.dispose();
    super.dispose();
  }

  void _resetAll() {
    setState(() {
      _savingsPct = 25.0;
      _diningCutPct = 20.0;
      _monthlyContribution = 250.0;
      _selectedGoalId = null;
      _subscriptions = SubscriptionSandboxCalculator.defaultSubscriptions();
      _customError = null;
      _customNameCtrl.clear();
      _customValCtrl.clear();
    });
  }

  void _toggleSubscription(String id) {
    setState(() {
      _subscriptions = _subscriptions
          .map((s) => s.id == id ? s.copyWith(isActive: !s.isActive) : s)
          .toList();
    });
  }

  void _addCustomSubscription() {
    final err = SubscriptionSandboxCalculator.validateCustomSubscription(
      _customNameCtrl.text,
      _customValCtrl.text,
    );
    if (err != null) {
      setState(() => _customError = err);
      return;
    }
    final cleanedName =
        SubscriptionSandboxCalculator.sanitizeName(_customNameCtrl.text);
    final cost = double.parse(_customValCtrl.text.replaceAll(',', '').trim());
    setState(() {
      _customError = null;
      _subscriptions = [
        ..._subscriptions,
        SimulatedSubscription(
          id: 'custom_${_customSubCounter++}',
          name: cleanedName,
          monthlyCost: cost,
          isActive: true,
          isCustom: true,
        ),
      ];
      _customNameCtrl.clear();
      _customValCtrl.clear();
    });
  }

  void _removeCustomSubscription(String id) {
    setState(() {
      _subscriptions = _subscriptions.where((s) => s.id != id).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    SavingsGoalProvider? goalsProvider;
    try {
      goalsProvider = context.watch<SavingsGoalProvider>();
    } on ProviderNotFoundException {
      goalsProvider = null;
    }

    final result = SubscriptionSandboxCalculator.calculate(
      savingsPct: _savingsPct,
      diningCutPct: _diningCutPct,
      subscriptions: _subscriptions,
    );
    final savingsMonthlyGain = result.savingsMonthlyGain;
    final diningMonthlySaved = result.diningMonthlySaved;
    final recurringDeduction = result.recurringDeduction;
    final total6MoDelta = result.total6MoDelta;
    final simulated6MoTotal = result.simulated6MoTotal;
    final isPositive = result.isPositive;
    final goals = goalsProvider?.activeGoals ?? const <SavingsGoal>[];
    SavingsGoal? selectedGoal;
    for (final goal in goals) {
      if (goal.id == _selectedGoalId) {
        selectedGoal = goal;
        break;
      }
    }
    selectedGoal ??= goals.isNotEmpty ? goals.first : null;
    final currency = CurrencyProvider.activeCurrency(context);
    final projection = selectedGoal == null
        ? null
        : GoalSavingsProjection.calculate(
            currentSavedAmount: selectedGoal.currentSavedAmount,
            targetAmount: selectedGoal.targetAmount,
            monthlyContribution: _monthlyContribution + diningMonthlySaved,
          );

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.account_balance_wallet,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 8),
            const Text(
              'FinWise',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none,
                color: AppColors.textMuted),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: const Text('AY',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryFixedDim.withValues(alpha: 0.35),
                  borderRadius:
                      BorderRadius.circular(AppTheme.pillBorderRadius),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.science_outlined,
                        size: 14, color: AppColors.primary),
                    SizedBox(width: 6),
                    Text(
                      'PREDICTIVE SANDBOX',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'What-If? Scenario Simulator',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface),
              ),
              const SizedBox(height: 4),
              const Text(
                'Adjust variables to visualize how daily habits impact your future cash flow and student savings.',
                style: TextStyle(
                    fontSize: 12, color: AppColors.textMuted, height: 1.4),
              ),
              const SizedBox(height: AppTheme.sectionSpacing),

              _buildGoalProjection(
                selectedGoal: selectedGoal,
                goals: goals,
                projection: projection,
                currency: currency,
                diningMonthlySaved: diningMonthlySaved,
              ),
              const SizedBox(height: 18),

              // 2. Live Simulation Impact Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryContainer],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius:
                      BorderRadius.circular(AppTheme.cardBorderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.auto_graph,
                                  color: AppColors.secondaryFixed, size: 18),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  '6-Month Savings Outlook',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryFixedDim),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isPositive
                                ? AppColors.growthMintSubtle
                                : AppColors.alertCoralSubtle,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isPositive
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                size: 12,
                                color: isPositive
                                    ? AppColors.secondary
                                    : AppColors.alertCoral,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${isPositive ? '+' : '-'}${CurrencyFormatter.format(total6MoDelta.abs(), currency: currency, decimalDigits: 0)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isPositive
                                      ? AppColors.secondary
                                      : AppColors.alertCoral,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('Projected Savings by Term End',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.primaryFixedDim)),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            CurrencyFormatter.format(
                              simulated6MoTotal,
                              currency: currency,
                              decimalDigits: 0,
                            ),
                            style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: -0.5),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            CurrencyFormatter.format(
                              SubscriptionSandboxCalculator.baseline6MoTotal,
                              currency: currency,
                              decimalDigits: 0,
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.primaryFixedDim,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Comparative Visual Bars
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Current Path',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primaryFixedDim)),
                            Text(
                              CurrencyFormatter.format(
                                SubscriptionSandboxCalculator.baseline6MoTotal,
                                currency: currency,
                                decimalDigits: 0,
                              ),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.primaryFixedDim,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: 0.72,
                            minHeight: 6,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.15),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.primaryFixedDim),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Simulated Plan',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                            Text(
                              CurrencyFormatter.format(
                                simulated6MoTotal,
                                currency: currency,
                                decimalDigits: 0,
                              ),
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondaryFixed),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: (simulated6MoTotal / 5400.0).clamp(0.2, 1.0),
                            minHeight: 8,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.15),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.secondaryFixed),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Goal Milestone Acceleration
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius:
                            BorderRadius.circular(AppTheme.inputBorderRadius),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.laptop_mac,
                                size: 20, color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Goal Acceleration',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.secondaryFixed),
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(Icons.bolt,
                                        size: 13,
                                        color: AppColors.secondaryFixed),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isPositive
                                      ? 'MacBook Pro goal reached 1.3 mos sooner (Oct vs Dec)!'
                                      : 'MacBook Pro goal delayed slightly due to added expenses.',
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // 3. Variable Adjustments Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Variable Adjustments',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _resetAll,
                    icon: const Icon(Icons.restart_alt,
                        size: 16, color: AppColors.primary),
                    label: const Text('Reset',
                        style:
                            TextStyle(fontSize: 12, color: AppColors.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Control 1: Monthly Savings Slider
              Container(
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius:
                      BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderNeutral),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.savings,
                                  color: AppColors.primary, size: 18),
                              SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Monthly Savings Share',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.onSurface)),
                                    Text('Current default: 15%',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textMuted)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('${_savingsPct.toInt()}%',
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary)),
                            Text(
                              '${savingsMonthlyGain >= 0 ? '+' : ''}${CurrencyFormatter.format(savingsMonthlyGain.abs(), currency: currency, decimalDigits: 0)}/mo',
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Slider(
                      value: _savingsPct,
                      min: 10,
                      max: 40,
                      divisions: 30,
                      activeColor: AppColors.primary,
                      onChanged: (val) => setState(() => _savingsPct = val),
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('10% (Min)',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textMuted)))),
                        SizedBox(width: 4),
                        Flexible(
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Smart Allocation',
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary)))),
                        SizedBox(width: 4),
                        Flexible(
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('40% (Aggressive)',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textMuted)))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Control 2: Cut Dining Out Spend Slider
              Container(
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius:
                      BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderNeutral),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.restaurant,
                                  color: AppColors.secondary, size: 18),
                              SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Cut Dining Out Spend',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.onSurface)),
                                    Text(
                                      'Base: ${CurrencyFormatter.format(SubscriptionSandboxCalculator.diningBudget, currency: currency, decimalDigits: 0)}/month',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('-${_diningCutPct.toInt()}%',
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.secondary)),
                            Text(
                              '+${CurrencyFormatter.format(diningMonthlySaved, currency: currency, decimalDigits: 0)} saved',
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Slider(
                      value: _diningCutPct,
                      min: 0,
                      max: 50,
                      divisions: 10,
                      activeColor: AppColors.secondary,
                      onChanged: (val) => setState(() => _diningCutPct = val),
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('0% (Status Quo)',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textMuted)))),
                        SizedBox(width: 4),
                        Flexible(
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Smart Trim',
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.secondary)))),
                        SizedBox(width: 4),
                        Flexible(
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('-50% (Max Frugal)',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textMuted)))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Control 3: Recurring Commitments
              Container(
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius:
                      BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderNeutral),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.event_repeat,
                                  color: AppColors.onSurface, size: 18),
                              SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Recurring Commitments',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.onSurface)),
                                    Text(
                                        'Simulate ongoing monthly subscriptions',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textMuted)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: recurringDeduction > 0
                                ? AppColors.alertCoralSubtle
                                : AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '-${CurrencyFormatter.format(recurringDeduction, currency: currency, decimalDigits: 0)}/mo',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: recurringDeduction > 0
                                  ? AppColors.alertCoral
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children:
                          _subscriptions.where((s) => !s.isCustom).map((sub) {
                        final isFirst = sub.id == 'gym';
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: isFirst ? 10 : 0),
                            child: _buildSubscriptionToggle(
                              title: sub.name,
                              cost:
                                  '${CurrencyFormatter.format(sub.monthlyCost, currency: currency, decimalDigits: sub.monthlyCost.truncateToDouble() == sub.monthlyCost ? 0 : 2)}/mo',
                              icon: sub.id == 'gym'
                                  ? Icons.fitness_center
                                  : Icons.tv,
                              isActive: sub.isActive,
                              onToggle: () => _toggleSubscription(sub.id),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Divider(
                        height: 1, color: AppColors.surfaceContainerHigh),
                    const SizedBox(height: 12),
                    const Text(
                      'Add Custom Subscription',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            key: const Key('customSubNameField'),
                            controller: _customNameCtrl,
                            decoration: const InputDecoration(
                              hintText: 'e.g. Spotify',
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            key: const Key('customSubCostField'),
                            controller: _customValCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              hintText: '$currency/mo',
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          key: const Key('addCustomSubButton'),
                          onPressed: _addCustomSubscription,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                    if (_customError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _customError!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.alertCoral,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    if (_subscriptions.any((s) => s.isCustom)) ...[
                      const SizedBox(height: 10),
                      ..._subscriptions
                          .where((s) => s.isCustom)
                          .map((sub) => Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: sub.isActive
                                          ? AppColors.alertCoral
                                              .withValues(alpha: 0.4)
                                          : AppColors.borderNeutral,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${sub.name} (${CurrencyFormatter.format(sub.monthlyCost, currency: currency)}/mo)',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.onSurface,
                                            decoration: sub.isActive
                                                ? TextDecoration.none
                                                : TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ),
                                      Switch(
                                        key: Key('toggleCustomSub_${sub.id}'),
                                        value: sub.isActive,
                                        activeThumbColor: AppColors.alertCoral,
                                        onChanged: (_) =>
                                            _toggleSubscription(sub.id),
                                      ),
                                      IconButton(
                                        key: Key('removeCustomSub_${sub.id}'),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                          color: AppColors.textMuted,
                                        ),
                                        onPressed: () =>
                                            _removeCustomSubscription(sub.id),
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Action Buttons
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    setState(() => _isSavingPlan = true);
                    await Future.delayed(const Duration(milliseconds: 700));
                    if (!mounted) return;
                    setState(() => _isSavingPlan = false);
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Simulated plan successfully applied to your active budget!'),
                        backgroundColor: AppColors.secondary,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppTheme.inputBorderRadius)),
                  ),
                  child: _isSavingPlan
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle, size: 18),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Apply Changes to My Budget',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 80), // Padding for bottom nav
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalProjection({
    required SavingsGoal? selectedGoal,
    required List<SavingsGoal> goals,
    required GoalSavingsProjection? projection,
    required String currency,
    required double diningMonthlySaved,
  }) {
    return Container(
      key: const Key('goalSavingsProjection'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.borderNeutral),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Savings Goal Projection',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Preview how a monthly contribution and expense cuts change your goal timeline.',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          if (selectedGoal == null) ...[
            const SizedBox(height: 12),
            const Text(
              'Create a savings goal to see its projected completion date.',
              key: Key('noSavingsGoalProjection'),
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ] else ...[
            const SizedBox(height: 12),
            if (goals.length > 1)
              DropdownButtonFormField<String>(
                value: selectedGoal.id,
                decoration: const InputDecoration(
                  labelText: 'Savings goal',
                  isDense: true,
                ),
                items: goals
                    .map(
                      (goal) => DropdownMenuItem<String>(
                        value: goal.id,
                        child: Text(goal.goalName),
                      ),
                    )
                    .toList(),
                onChanged: (id) => setState(() => _selectedGoalId = id),
              )
            else
              Text(
                selectedGoal.goalName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Extra monthly contribution',
                    style: TextStyle(fontSize: 12, color: AppColors.onSurface),
                  ),
                ),
                Text(
                  CurrencyFormatter.format(
                    _monthlyContribution,
                    currency: currency,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            Slider(
              key: const Key('monthlyContributionSlider'),
              value: _monthlyContribution,
              min: 0,
              max: 2000,
              divisions: 40,
              onChanged: (value) =>
                  setState(() => _monthlyContribution = value),
            ),
            Text(
              'Includes ${CurrencyFormatter.format(diningMonthlySaved, currency: currency)} monthly expense savings.',
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: projection!.progressFractionAtSixMonths,
                minHeight: 8,
                backgroundColor: AppColors.surfaceContainerHigh,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.secondary),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'In 6 months: ${CurrencyFormatter.format(projection.projectedAmountAtSixMonths, currency: currency)} / ${CurrencyFormatter.format(selectedGoal.targetAmount, currency: currency)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              selectedGoal.targetAmount <= 0
                  ? 'Set a positive target to estimate completion.'
                  : projection.monthsToCompletion == 0
                      ? 'This goal is already complete.'
                      : projection.estimatedCompletionDate == null
                          ? 'Set a contribution above zero to estimate completion.'
                          : 'Estimated completion: ${DateFormat('MMM yyyy').format(projection.estimatedCompletionDate!)}',
              key: const Key('goalCompletionEstimate'),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubscriptionToggle({
    required String title,
    required String cost,
    required IconData icon,
    required bool isActive,
    required VoidCallback onToggle,
  }) {
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.growthMintSubtle
              : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
          border: Border.all(
              color: isActive ? AppColors.secondary : AppColors.borderNeutral),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(icon,
                      size: 18,
                      color:
                          isActive ? AppColors.secondary : AppColors.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurface)),
                        Text(cost,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 10, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              isActive ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 16,
              color: isActive ? AppColors.secondary : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

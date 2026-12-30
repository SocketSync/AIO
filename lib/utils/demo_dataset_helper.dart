import '../models/finwise_extensions_models.dart';
import '../models/savings_goal.dart';
import '../models/transaction_record.dart';
import '../providers/finwise_extensions_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/transaction_provider.dart';

class DemoDatasetBundle {
  final List<TransactionRecord> transactions;
  final List<SavingsGoal> goals;
  final List<TripGroup> trips;
  final Map<String, String> txTripLinks;
  final Map<String, SplitOffsetRecord> splitOffsets;
  final List<InvestmentHolding> holdings;

  const DemoDatasetBundle({
    required this.transactions,
    required this.goals,
    required this.trips,
    required this.txTripLinks,
    required this.splitOffsets,
    required this.holdings,
  });
}

/// Realistic Malaysian MYR demo dataset builder & one-click reset helper
/// ported from `demo-dataset.js`.
class DemoDatasetHelper {
  static DemoDatasetBundle buildSampleBundle({
    String userId = 'demo_user',
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    DateTime daysAgo(int d) => DateTime(now.year, now.month, now.day).subtract(Duration(days: d));
    DateTime daysAhead(int d) => DateTime(now.year, now.month, now.day).add(Duration(days: d));

    final txs = <TransactionRecord>[
      TransactionRecord(
        id: 'demo_tx_salary',
        userId: userId,
        title: 'Monthly Salary',
        amount: 5500.00,
        type: TransactionType.income,
        categoryId: 'salary',
        accountType: 'Bank',
        accountName: 'Maybank',
        date: daysAgo(12),
        notes: 'Tech company payroll',
      ),
      TransactionRecord(
        id: 'demo_tx_flight',
        userId: userId,
        title: 'AirAsia Flight KUL-KIX',
        amount: 1280.00,
        type: TransactionType.expense,
        categoryId: 'transportation',
        accountType: 'Bank',
        accountName: 'Hong Leong Bank',
        date: daysAgo(10),
        notes: 'Osaka return ticket',
      ),
      TransactionRecord(
        id: 'demo_tx_dinner',
        userId: userId,
        title: 'Group Hotpot Dinner',
        amount: 160.00,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        accountType: 'E-Wallet',
        accountName: "Touch 'n Go eWallet",
        date: daysAgo(3),
        receiptItems: const [
          {'item_name': 'Hotpot Combo', 'quantity': 1, 'price': 120.0, 'category': 'Food & Dining'},
          {'item_name': 'Drinks', 'quantity': 4, 'price': 10.0, 'category': 'Food & Dining'},
        ],
      ),
      TransactionRecord(
        id: 'demo_tx_groceries',
        userId: userId,
        title: 'Jaya Grocer',
        amount: 148.50,
        type: TransactionType.expense,
        categoryId: 'groceries',
        accountType: 'Bank',
        accountName: 'CIMB Bank',
        date: daysAgo(5),
      ),
      TransactionRecord(
        id: 'demo_tx_coffee',
        userId: userId,
        title: 'Zus Coffee',
        amount: 14.90,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        accountType: 'E-Wallet',
        accountName: 'MAE',
        date: daysAgo(1),
      ),
      TransactionRecord(
        id: 'demo_tx_hotel',
        userId: userId,
        title: 'Osaka Namba Hotel Deposit',
        amount: 640.00,
        type: TransactionType.expense,
        categoryId: 'travel',
        accountType: 'Bank',
        accountName: 'Maybank',
        date: daysAgo(7),
      ),
      TransactionRecord(
        id: 'demo_tx_electric',
        userId: userId,
        title: 'TNB Electricity Bill',
        amount: 95.40,
        type: TransactionType.expense,
        categoryId: 'bills_utilities',
        accountType: 'Bank',
        accountName: 'Maybank',
        date: daysAgo(6),
      ),
      TransactionRecord(
        id: 'demo_tx_shopping',
        userId: userId,
        title: 'Uniqlo Essentials',
        amount: 129.00,
        type: TransactionType.expense,
        categoryId: 'shopping',
        accountType: 'E-Wallet',
        accountName: 'ShopeePay',
        date: daysAgo(4),
      ),
      TransactionRecord(
        id: 'demo_tx_grab',
        userId: userId,
        title: 'Grab Ride to KL Sentral',
        amount: 24.00,
        type: TransactionType.expense,
        categoryId: 'transportation',
        accountType: 'E-Wallet',
        accountName: 'GrabPay',
        date: daysAgo(2),
      ),
      TransactionRecord(
        id: 'demo_tx_freelance',
        userId: userId,
        title: 'Freelance UI Review',
        amount: 800.00,
        type: TransactionType.income,
        categoryId: 'freelance',
        accountType: 'Bank',
        accountName: 'Public Bank',
        date: daysAgo(8),
      ),
      TransactionRecord(
        id: 'demo_tx_telco',
        userId: userId,
        title: 'Maxis Fibre & Mobile',
        amount: 139.00,
        type: TransactionType.expense,
        categoryId: 'bills_utilities',
        accountType: 'Bank',
        accountName: 'Maybank',
        date: daysAgo(9),
      ),
      TransactionRecord(
        id: 'demo_tx_lunch',
        userId: userId,
        title: 'Chicken Rice Lunch',
        amount: 12.50,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        accountType: 'Cash',
        accountName: 'Cash',
        date: now,
      ),
    ];

    final goals = <SavingsGoal>[
      SavingsGoal(
        id: 'demo_goal_japan',
        userId: userId,
        goalName: 'Japan27 Trip Fund',
        targetAmount: 6000.0,
        currentSavedAmount: 3850.0,
        targetDate: daysAhead(120),
        createdAt: daysAgo(30),
        updatedAt: now,
      ),
      SavingsGoal(
        id: 'demo_goal_emergency',
        userId: userId,
        goalName: 'Emergency Fund',
        targetAmount: 10000.0,
        currentSavedAmount: 9200.0,
        targetDate: daysAhead(45),
        createdAt: daysAgo(60),
        updatedAt: now,
      ),
      SavingsGoal(
        id: 'demo_goal_laptop',
        userId: userId,
        goalName: 'Upgrade Laptop',
        targetAmount: 5200.0,
        currentSavedAmount: 2100.0,
        targetDate: daysAhead(12),
        createdAt: daysAgo(20),
        updatedAt: now,
      ),
    ];

    final trips = <TripGroup>[
      TripGroup(
        id: 'demo_trip_japan27',
        name: 'Japan27',
        budget: 4500.0,
        note: 'Osaka & Kyoto spring itinerary',
        createdAt: daysAgo(15),
      ),
    ];

    final txTripLinks = <String, String>{
      'demo_tx_flight': 'demo_trip_japan27',
      'demo_tx_hotel': 'demo_trip_japan27',
    };

    final splitOffsets = <String, SplitOffsetRecord>{
      'demo_tx_dinner': SplitOffsetRecord(
        mode: 'payback',
        entries: [
          PaybackEntry(id: 'demo_pb_1', amount: 40.0, expr: '40', addedAt: daysAgo(2)),
          PaybackEntry(id: 'demo_pb_2', amount: 35.0, expr: '35', addedAt: daysAgo(1)),
        ],
        updatedAt: daysAgo(1),
      ),
    };

    final holdings = <InvestmentHolding>[
      InvestmentHolding(
        id: 'demo_hold_maybank',
        symbol: '1155.KL',
        name: 'Maybank',
        market: 'MY',
        currency: 'MYR',
        quantity: 500,
        avgCost: 10.10,
        lastClosePrice: 10.48,
        previousClose: 10.40,
        lastSyncedAt: now,
      ),
      InvestmentHolding(
        id: 'demo_hold_aapl',
        symbol: 'AAPL',
        name: 'Apple Inc.',
        market: 'US',
        currency: 'USD',
        quantity: 5,
        avgCost: 215.00,
        lastClosePrice: 229.50,
        previousClose: 226.80,
        lastSyncedAt: now,
      ),
    ];

    return DemoDatasetBundle(
      transactions: txs,
      goals: goals,
      trips: trips,
      txTripLinks: txTripLinks,
      splitOffsets: splitOffsets,
      holdings: holdings,
    );
  }

  static DemoDatasetBundle resetDemoData({
    required TransactionProvider txProvider,
    required SavingsGoalProvider goalProvider,
    required FinWiseExtensionsProvider extProvider,
    String userId = 'demo_user',
  }) {
    final bundle = buildSampleBundle(userId: userId);
    txProvider.replaceTransactionsForDemo(bundle.transactions, userId: userId);
    goalProvider.replaceGoalsForDemo(bundle.goals, userId: userId);
    extProvider.replaceStateForDemo(
      trips: bundle.trips,
      txTripLinks: bundle.txTripLinks,
      splitOffsets: bundle.splitOffsets,
      holdings: bundle.holdings,
    );
    return bundle;
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/finance_models.dart';

/// Holds fictional local personal finance state across Dashboard, Activity,
/// Analytics, Wallet, and Profile. Zero real financial network calls.
class FinanceService extends ChangeNotifier {
  FinanceService() {
    _resetSeedData();
  }

  late List<TransactionModel> _transactions;
  late List<CardModel> _cards;
  late List<SavingsGoalModel> _goals;
  late List<BudgetAllocationModel> _budgets;
  late UserProfileModel _profile;

  double _checkingBalance = 14820.45;
  double _vaultBalance = 34100.20;
  bool _isRefreshing = false;
  String? _loadError;

  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  List<CardModel> get cards => List.unmodifiable(_cards);
  List<SavingsGoalModel> get goals => List.unmodifiable(_goals);
  List<BudgetAllocationModel> get budgets => List.unmodifiable(_budgets);
  UserProfileModel get profile => _profile;

  double get checkingBalance => _checkingBalance;
  double get vaultBalance => _vaultBalance;
  double get totalNetWorth => _checkingBalance + _vaultBalance;
  bool get isRefreshing => _isRefreshing;
  String? get loadError => _loadError;

  double get monthlyIncome => _transactions
      .where((TransactionModel t) => t.amount > 0)
      .fold<double>(0, (double sum, TransactionModel t) => sum + t.amount);

  double get monthlyExpenses => _transactions
      .where((TransactionModel t) => t.amount < 0)
      .fold<double>(0, (double sum, TransactionModel t) => sum + t.amount.abs());

  double get savingsRate => monthlyIncome <= 0
      ? 0
      : ((monthlyIncome - monthlyExpenses) / monthlyIncome).clamp(0.0, 1.0);

  List<CashflowPoint> cashflowSeries(int timeframeIndex) {
    return switch (timeframeIndex) {
      0 => const <CashflowPoint>[
          CashflowPoint(label: 'Mon', income: 420, expense: 185),
          CashflowPoint(label: 'Tue', income: 180, expense: 240),
          CashflowPoint(label: 'Wed', income: 950, expense: 310),
          CashflowPoint(label: 'Thu', income: 120, expense: 195),
          CashflowPoint(label: 'Fri', income: 1450, expense: 410),
          CashflowPoint(label: 'Sat', income: 0, expense: 290),
          CashflowPoint(label: 'Sun', income: 310, expense: 115),
        ],
      1 => const <CashflowPoint>[
          CashflowPoint(label: 'Jul', income: 6420, expense: 3890),
          CashflowPoint(label: 'Aug', income: 6580, expense: 4120),
          CashflowPoint(label: 'Sep', income: 6810, expense: 3740),
          CashflowPoint(label: 'Oct', income: 7190, expense: 4280),
          CashflowPoint(label: 'Nov', income: 6940, expense: 3610),
          CashflowPoint(label: 'Dec', income: 7480, expense: 3490),
        ],
      _ => const <CashflowPoint>[
          CashflowPoint(label: 'Q1', income: 19400, expense: 11850),
          CashflowPoint(label: 'Q2', income: 20150, expense: 12400),
          CashflowPoint(label: 'Q3', income: 19810, expense: 11750),
          CashflowPoint(label: 'Q4', income: 21610, expense: 11380),
        ],
    };
  }

  Map<TransactionCategory, double> spendingByCategory() {
    final Map<TransactionCategory, double> totals =
        <TransactionCategory, double>{};
    for (final TransactionModel tx in _transactions) {
      if (tx.amount >= 0) continue;
      totals[tx.category] = (totals[tx.category] ?? 0) + tx.amount.abs();
    }
    return totals;
  }

  Future<void> refresh({bool simulateError = false}) async {
    _isRefreshing = true;
    _loadError = null;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 450));
    _isRefreshing = false;
    if (simulateError) {
      _loadError = 'Unable to sync local ledger preview. Tap retry to restore.';
    }
    notifyListeners();
  }

  void clearError() {
    _loadError = null;
    notifyListeners();
  }

  void toggleCardFreeze(String cardId) {
    _cards = _cards
        .map(
          (CardModel c) =>
              c.id == cardId ? c.copyWith(isFrozen: !c.isFrozen) : c,
        )
        .toList();
    notifyListeners();
  }

  void updateCardLimit(String cardId, double newLimit) {
    _cards = _cards
        .map(
          (CardModel c) =>
              c.id == cardId ? c.copyWith(monthlyLimit: newLimit) : c,
        )
        .toList();
    notifyListeners();
  }

  void recordTransaction({
    required String merchant,
    required double amount,
    required TransactionCategory category,
    String? note,
  }) {
    final TransactionModel entry = TransactionModel(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      merchant: merchant,
      category: category,
      amount: amount,
      timestamp: DateTime.now(),
      status: TransactionStatus.settled,
      accountName: 'Valence Checking ••4812',
      note: note,
      referenceCode: 'VLR-${1040 + _transactions.length}',
    );
    _transactions = <TransactionModel>[entry, ..._transactions];
    _checkingBalance = (_checkingBalance + amount).clamp(0.0, 99999999.0);
    if (amount < 0) {
      _budgets = _budgets.map((BudgetAllocationModel b) {
        if (b.category != category) return b;
        return BudgetAllocationModel(
          category: b.category,
          limit: b.limit,
          spent: b.spent + amount.abs(),
        );
      }).toList();
    }
    notifyListeners();
  }

  void recategorizeTransaction(String txId, TransactionCategory category) {
    _transactions = _transactions
        .map(
          (TransactionModel t) =>
              t.id == txId ? t.copyWith(category: category) : t,
        )
        .toList();
    notifyListeners();
  }

  bool contributeToGoal(String goalId, double amount) {
    if (amount <= 0 || amount > _checkingBalance) return false;
    _checkingBalance -= amount;
    _vaultBalance += amount;
    String goalTitle = 'Savings Vault';
    _goals = _goals.map((SavingsGoalModel g) {
      if (g.id != goalId) return g;
      goalTitle = g.title;
      return g.copyWith(savedAmount: g.savedAmount + amount);
    }).toList();
    _transactions = <TransactionModel>[
      TransactionModel(
        id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
        merchant: 'Vault Deposit • $goalTitle',
        category: TransactionCategory.transfer,
        amount: -amount,
        timestamp: DateTime.now(),
        status: TransactionStatus.settled,
        accountName: 'Valence Checking ••4812',
        note: 'Internal transfer to $goalTitle',
        referenceCode: 'VLR-${1040 + _transactions.length}',
      ),
      ..._transactions,
    ];
    notifyListeners();
    return true;
  }

  void updateProfile({
    required String fullName,
    required String email,
    required String phone,
  }) {
    _profile = _profile.copyWith(
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
    );
    notifyListeners();
  }

  void _resetSeedData() {
    final DateTime now = DateTime(2026, 12, 5, 18, 30);
    _profile = const UserProfileModel(
      fullName: 'RAM',
      email: 'ram@valence.demo',
      phone: '+1 (415) 555-0194',
      tierLabel: 'Valence Private',
      memberSince: 'Member since 2024',
      currencyCode: 'INR',
    );

    _cards = const <CardModel>[
      CardModel(
        id: 'card_metal',
        label: 'Valence Obsidian',
        lastFour: '4812',
        network: 'VISA',
        isVirtual: false,
        balance: 14820.45,
        monthlyLimit: 5000,
        monthlySpent: 2340,
        isFrozen: false,
        expiry: '09/29',
      ),
      CardModel(
        id: 'card_virtual',
        label: 'Virtual Subscriptions',
        lastFour: '9034',
        network: 'VISA',
        isVirtual: true,
        balance: 1650.00,
        monthlyLimit: 1500,
        monthlySpent: 412,
        isFrozen: false,
        expiry: '04/28',
      ),
    ];

    _goals = const <SavingsGoalModel>[
      SavingsGoalModel(
        id: 'goal_reserve',
        title: 'Emergency Reserve',
        targetAmount: 25000,
        savedAmount: 19400,
        targetDateLabel: 'Target Q1 2027',
        icon: Icons.shield_outlined,
      ),
      SavingsGoalModel(
        id: 'goal_kyoto',
        title: 'Kyoto Architectural Trip',
        targetAmount: 6500,
        savedAmount: 4820,
        targetDateLabel: 'Target Oct 2027',
        icon: Icons.flight_takeoff_rounded,
      ),
      SavingsGoalModel(
        id: 'goal_studio',
        title: 'Studio Workstation',
        targetAmount: 4200,
        savedAmount: 3180,
        targetDateLabel: 'Target Mar 2027',
        icon: Icons.laptop_mac_rounded,
      ),
    ];

    _budgets = const <BudgetAllocationModel>[
      BudgetAllocationModel(
        category: TransactionCategory.housing,
        limit: 2200,
        spent: 1950,
      ),
      BudgetAllocationModel(
        category: TransactionCategory.groceries,
        limit: 700,
        spent: 468,
      ),
      BudgetAllocationModel(
        category: TransactionCategory.dining,
        limit: 450,
        spent: 284,
      ),
      BudgetAllocationModel(
        category: TransactionCategory.software,
        limit: 220,
        spent: 148,
      ),
    ];

    _transactions = <TransactionModel>[
      TransactionModel(
        id: 'tx_1',
        merchant: 'Kestrel Coffee Roasters',
        category: TransactionCategory.dining,
        amount: -14.80,
        timestamp: now.subtract(const Duration(hours: 2)),
        status: TransactionStatus.settled,
        accountName: 'Obsidian ••4812',
        note: 'Morning espresso & pastry',
        referenceCode: 'VLR-1028',
      ),
      TransactionModel(
        id: 'tx_2',
        merchant: 'Whole Harvest Market',
        category: TransactionCategory.groceries,
        amount: -124.60,
        timestamp: now.subtract(const Duration(hours: 6)),
        status: TransactionStatus.settled,
        accountName: 'Obsidian ••4812',
        note: 'Weekly pantry groceries',
        referenceCode: 'VLR-1027',
      ),
      TransactionModel(
        id: 'tx_3',
        merchant: 'Northwind Design',
        category: TransactionCategory.income,
        amount: 4250.00,
        timestamp: now.subtract(const Duration(days: 1, hours: 3)),
        status: TransactionStatus.settled,
        accountName: 'Checking ••4812',
        note: 'December design systems retainer',
        referenceCode: 'VLR-1026',
      ),
      TransactionModel(
        id: 'tx_4',
        merchant: 'Figma Organization',
        category: TransactionCategory.software,
        amount: -45.00,
        timestamp: now.subtract(const Duration(days: 1, hours: 7)),
        status: TransactionStatus.settled,
        accountName: 'Virtual ••9034',
        note: 'Monthly seat billing',
        referenceCode: 'VLR-1025',
      ),
      TransactionModel(
        id: 'tx_5',
        merchant: 'BART Bay Transit',
        category: TransactionCategory.transit,
        amount: -18.40,
        timestamp: now.subtract(const Duration(days: 2, hours: 1)),
        status: TransactionStatus.pending,
        accountName: 'Obsidian ••4812',
        referenceCode: 'VLR-1024',
      ),
      TransactionModel(
        id: 'tx_6',
        merchant: 'Sora Japanese Bistro',
        category: TransactionCategory.dining,
        amount: -86.50,
        timestamp: now.subtract(const Duration(days: 3, hours: 4)),
        status: TransactionStatus.settled,
        accountName: 'Obsidian ••4812',
        note: 'Team dinner',
        referenceCode: 'VLR-1023',
      ),
      TransactionModel(
        id: 'tx_7',
        merchant: 'Parkside Residences',
        category: TransactionCategory.housing,
        amount: -1950.00,
        timestamp: now.subtract(const Duration(days: 4, hours: 2)),
        status: TransactionStatus.settled,
        accountName: 'Checking ••4812',
        note: 'Monthly lease payment',
        referenceCode: 'VLR-1022',
      ),
      TransactionModel(
        id: 'tx_8',
        merchant: 'Forma Pilates Studio',
        category: TransactionCategory.wellness,
        amount: -64.00,
        timestamp: now.subtract(const Duration(days: 5, hours: 5)),
        status: TransactionStatus.settled,
        accountName: 'Obsidian ••4812',
        referenceCode: 'VLR-1021',
      ),
      TransactionModel(
        id: 'tx_9',
        merchant: 'Alder Cloud Compute',
        category: TransactionCategory.software,
        amount: -103.00,
        timestamp: now.subtract(const Duration(days: 6, hours: 3)),
        status: TransactionStatus.settled,
        accountName: 'Virtual ••9034',
        referenceCode: 'VLR-1020',
      ),
      TransactionModel(
        id: 'tx_10',
        merchant: 'Advisory Yield Dividend',
        category: TransactionCategory.income,
        amount: 3230.00,
        timestamp: now.subtract(const Duration(days: 7, hours: 2)),
        status: TransactionStatus.settled,
        accountName: 'Treasury Vault',
        referenceCode: 'VLR-1019',
      ),
    ];
  }
}

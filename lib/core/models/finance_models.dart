import 'package:material_ui/material_ui.dart';

enum TransactionCategory {
  income('Income', Icons.south_west_rounded),
  dining('Dining', Icons.restaurant_outlined),
  groceries('Groceries', Icons.shopping_bag_outlined),
  housing('Housing', Icons.home_outlined),
  transit('Transit', Icons.directions_transit_outlined),
  software('Software', Icons.devices_outlined),
  wellness('Wellness', Icons.spa_outlined),
  transfer('Transfer', Icons.swap_horiz_rounded);

  const TransactionCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum TransactionStatus {
  settled('Settled'),
  pending('Pending');

  const TransactionStatus(this.label);
  final String label;
}

@immutable
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.merchant,
    required this.category,
    required this.amount,
    required this.timestamp,
    required this.status,
    required this.accountName,
    this.note,
    this.referenceCode,
  });

  final String id;
  final String merchant;
  final TransactionCategory category;
  final double amount;
  final DateTime timestamp;
  final TransactionStatus status;
  final String accountName;
  final String? note;
  final String? referenceCode;

  bool get isIncome => amount > 0;

  TransactionModel copyWith({
    TransactionCategory? category,
    TransactionStatus? status,
    String? note,
  }) {
    return TransactionModel(
      id: id,
      merchant: merchant,
      category: category ?? this.category,
      amount: amount,
      timestamp: timestamp,
      status: status ?? this.status,
      accountName: accountName,
      note: note ?? this.note,
      referenceCode: referenceCode,
    );
  }
}

@immutable
class CardModel {
  const CardModel({
    required this.id,
    required this.label,
    required this.lastFour,
    required this.network,
    required this.isVirtual,
    required this.balance,
    required this.monthlyLimit,
    required this.monthlySpent,
    required this.isFrozen,
    required this.expiry,
  });

  final String id;
  final String label;
  final String lastFour;
  final String network;
  final bool isVirtual;
  final double balance;
  final double monthlyLimit;
  final double monthlySpent;
  final bool isFrozen;
  final String expiry;

  double get limitProgress =>
      monthlyLimit <= 0 ? 0 : (monthlySpent / monthlyLimit).clamp(0.0, 1.0);

  CardModel copyWith({
    bool? isFrozen,
    double? monthlyLimit,
    double? balance,
    double? monthlySpent,
  }) {
    return CardModel(
      id: id,
      label: label,
      lastFour: lastFour,
      network: network,
      isVirtual: isVirtual,
      balance: balance ?? this.balance,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      monthlySpent: monthlySpent ?? this.monthlySpent,
      isFrozen: isFrozen ?? this.isFrozen,
      expiry: expiry,
    );
  }
}

@immutable
class SavingsGoalModel {
  const SavingsGoalModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.targetDateLabel,
    required this.icon,
  });

  final String id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final String targetDateLabel;
  final IconData icon;

  double get progress =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  SavingsGoalModel copyWith({double? savedAmount}) {
    return SavingsGoalModel(
      id: id,
      title: title,
      targetAmount: targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      targetDateLabel: targetDateLabel,
      icon: icon,
    );
  }
}

@immutable
class BudgetAllocationModel {
  const BudgetAllocationModel({
    required this.category,
    required this.limit,
    required this.spent,
  });

  final TransactionCategory category;
  final double limit;
  final double spent;

  double get progress => limit <= 0 ? 0 : (spent / limit).clamp(0.0, 1.0);
  bool get isNearLimit => progress >= 0.85;
}

@immutable
class CashflowPoint {
  const CashflowPoint({
    required this.label,
    required this.income,
    required this.expense,
  });

  final String label;
  final double income;
  final double expense;
  double get net => income - expense;
}

@immutable
class UserProfileModel {
  const UserProfileModel({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.tierLabel,
    required this.memberSince,
    required this.currencyCode,
  });

  final String fullName;
  final String email;
  final String phone;
  final String tierLabel;
  final String memberSince;
  final String currencyCode;

  String get initials {
    final List<String> parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'V';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfileModel copyWith({
    String? fullName,
    String? email,
    String? phone,
  }) {
    return UserProfileModel(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      tierLabel: tierLabel,
      memberSince: memberSince,
      currencyCode: currencyCode,
    );
  }
}

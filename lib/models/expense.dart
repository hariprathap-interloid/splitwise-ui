enum SplitType {
  equal,
  exact,
  percentage,
  shares;

  String get displayName {
    switch (this) {
      case SplitType.equal:
        return 'Equally';
      case SplitType.exact:
        return 'Exact Amounts';
      case SplitType.percentage:
        return 'Percentages';
      case SplitType.shares:
        return 'By Shares';
    }
  }

  static SplitType fromString(String? val) {
    return SplitType.values.firstWhere(
      (e) => e.name.toLowerCase() == (val ?? '').toLowerCase(),
      orElse: () => SplitType.equal,
    );
  }
}

class ExpenseSplit {
  final String memberId;
  final double amount;
  final double? percentage;
  final int? shares;

  const ExpenseSplit({
    required this.memberId,
    required this.amount,
    this.percentage,
    this.shares,
  });

  Map<String, dynamic> toMap() {
    return {
      'memberId': memberId,
      'amount': amount,
      'percentage': percentage,
      'shares': shares,
    };
  }

  factory ExpenseSplit.fromMap(Map<String, dynamic> map) {
    return ExpenseSplit(
      memberId: map['memberId'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      percentage: (map['percentage'] as num?)?.toDouble(),
      shares: (map['shares'] as num?)?.toInt(),
    );
  }
}

class Expense {
  final String id;
  final String? groupId;
  final String title;
  final double amount;
  final String paidByMemberId;
  final SplitType splitType;
  final List<ExpenseSplit> splits;
  final String category;
  final DateTime date;
  final String? note;

  const Expense({
    required this.id,
    this.groupId,
    required this.title,
    required this.amount,
    required this.paidByMemberId,
    this.splitType = SplitType.equal,
    required this.splits,
    this.category = 'General',
    required this.date,
    this.note,
  });

  Expense copyWith({
    String? id,
    String? groupId,
    String? title,
    double? amount,
    String? paidByMemberId,
    SplitType? splitType,
    List<ExpenseSplit>? splits,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      paidByMemberId: paidByMemberId ?? this.paidByMemberId,
      splitType: splitType ?? this.splitType,
      splits: splits ?? this.splits,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'title': title,
      'amount': amount,
      'paidByMemberId': paidByMemberId,
      'splitType': splitType.name,
      'splits': splits.map((s) => s.toMap()).toList(),
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String? ?? '',
      groupId: map['groupId'] as String?,
      title: map['title'] as String? ?? 'Untitled Expense',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      paidByMemberId: map['paidByMemberId'] as String? ?? '',
      splitType: SplitType.fromString(map['splitType'] as String?),
      splits: (map['splits'] as List<dynamic>?)
              ?.map((e) => ExpenseSplit.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      category: map['category'] as String? ?? 'General',
      date: map['date'] != null
          ? DateTime.tryParse(map['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      note: map['note'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Expense && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

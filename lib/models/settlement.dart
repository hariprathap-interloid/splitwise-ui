class Settlement {
  final String id;
  final String? groupId;
  final String payerId;
  final String receiverId;
  final double amount;
  final DateTime date;
  final String? note;

  const Settlement({
    required this.id,
    this.groupId,
    required this.payerId,
    required this.receiverId,
    required this.amount,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'payerId': payerId,
      'receiverId': receiverId,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory Settlement.fromMap(Map<String, dynamic> map) {
    return Settlement(
      id: map['id'] as String? ?? '',
      groupId: map['groupId'] as String?,
      payerId: map['payerId'] as String? ?? '',
      receiverId: map['receiverId'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      date: map['date'] != null
          ? DateTime.tryParse(map['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      note: map['note'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Settlement && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

import 'dart:math';
import '../models/expense.dart';
import '../models/settlement.dart';

class SimplifiedDebt {
  final String fromMemberId;
  final String toMemberId;
  final double amount;

  const SimplifiedDebt({
    required this.fromMemberId,
    required this.toMemberId,
    required this.amount,
  });

  @override
  String toString() => '$fromMemberId owes $toMemberId: \$${amount.toStringAsFixed(2)}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SimplifiedDebt &&
          runtimeType == other.runtimeType &&
          fromMemberId == other.fromMemberId &&
          toMemberId == other.toMemberId &&
          (amount - other.amount).abs() < 0.01;

  @override
  int get hashCode => Object.hash(fromMemberId, toMemberId, (amount * 100).round());
}

class DebtSimplifier {
  /// Calculates the net balance for each member.
  /// Positive balance = member is owed money.
  /// Negative balance = member owes money.
  static Map<String, double> calculateNetBalances({
    required List<Expense> expenses,
    required List<Settlement> settlements,
    List<String>? candidateMemberIds,
  }) {
    final Map<String, double> net = {};

    if (candidateMemberIds != null) {
      for (final id in candidateMemberIds) {
        net[id] = 0.0;
      }
    }

    // Process expenses
    for (final exp in expenses) {
      net[exp.paidByMemberId] = (net[exp.paidByMemberId] ?? 0.0) + exp.amount;

      for (final split in exp.splits) {
        net[split.memberId] = (net[split.memberId] ?? 0.0) - split.amount;
      }
    }

    // Process settlements (payer gives money to receiver)
    for (final st in settlements) {
      net[st.payerId] = (net[st.payerId] ?? 0.0) + st.amount;
      net[st.receiverId] = (net[st.receiverId] ?? 0.0) - st.amount;
    }

    // Round all to 2 decimal places to avoid IEEE 754 precision issues
    final rounded = <String, double>{};
    net.forEach((k, v) {
      final r = (v * 100).round() / 100.0;
      if (r.abs() >= 0.009) {
        rounded[k] = r;
      } else {
        rounded[k] = 0.0;
      }
    });

    return rounded;
  }

  /// Min-Cash-Flow Algorithm: Reduces multiple pairwise debts down to the minimal
  /// number of transactions required to settle all debts.
  static List<SimplifiedDebt> simplifyDebts({
    required List<Expense> expenses,
    required List<Settlement> settlements,
    List<String>? candidateMemberIds,
  }) {
    final balances = calculateNetBalances(
      expenses: expenses,
      settlements: settlements,
      candidateMemberIds: candidateMemberIds,
    );

    // Build mutable creditors (positive balance) and debtors (negative balance)
    final creditors = <_MemberBalance>[];
    final debtors = <_MemberBalance>[];

    balances.forEach((memberId, balance) {
      final cents = (balance * 100).round();
      if (cents > 0) {
        creditors.add(_MemberBalance(memberId, cents));
      } else if (cents < 0) {
        debtors.add(_MemberBalance(memberId, -cents));
      }
    });

    final simplifiedDebts = <SimplifiedDebt>[];

    while (creditors.isNotEmpty && debtors.isNotEmpty) {
      // Sort to match largest creditor with largest debtor
      creditors.sort((a, b) => b.cents.compareTo(a.cents));
      debtors.sort((a, b) => b.cents.compareTo(a.cents));

      final creditor = creditors.first;
      final debtor = debtors.first;

      final transferCents = min(creditor.cents, debtor.cents);
      if (transferCents > 0) {
        simplifiedDebts.add(SimplifiedDebt(
          fromMemberId: debtor.memberId,
          toMemberId: creditor.memberId,
          amount: transferCents / 100.0,
        ));
      }

      creditor.cents -= transferCents;
      debtor.cents -= transferCents;

      if (creditor.cents == 0) {
        creditors.removeAt(0);
      }
      if (debtor.cents == 0) {
        debtors.removeAt(0);
      }
    }

    return simplifiedDebts;
  }
}

class _MemberBalance {
  final String memberId;
  int cents;

  _MemberBalance(this.memberId, this.cents);
}

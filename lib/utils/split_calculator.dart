import '../models/expense.dart';

class SplitCalculationResult {
  final bool isValid;
  final String? errorMessage;
  final List<ExpenseSplit> splits;

  const SplitCalculationResult({
    required this.isValid,
    this.errorMessage,
    required this.splits,
  });

  factory SplitCalculationResult.error(String message) {
    return SplitCalculationResult(
      isValid: false,
      errorMessage: message,
      splits: [],
    );
  }

  factory SplitCalculationResult.success(List<ExpenseSplit> splits) {
    return SplitCalculationResult(
      isValid: true,
      splits: splits,
    );
  }
}

class SplitCalculator {
  /// Splits total amount equally among memberIds, handling rounding remainders
  /// down to the exact cent so the sum always matches totalAmount exactly.
  static SplitCalculationResult calculateEqualSplit({
    required double totalAmount,
    required List<String> memberIds,
  }) {
    if (memberIds.isEmpty) {
      return SplitCalculationResult.error('At least one member must be selected.');
    }
    if (totalAmount <= 0) {
      return SplitCalculationResult.error('Amount must be greater than zero.');
    }

    final totalCents = (totalAmount * 100).round();
    final count = memberIds.length;
    final baseCents = totalCents ~/ count;
    final remainder = totalCents % count;

    final splits = <ExpenseSplit>[];
    for (int i = 0; i < count; i++) {
      final cents = baseCents + (i < remainder ? 1 : 0);
      splits.add(ExpenseSplit(
        memberId: memberIds[i],
        amount: cents / 100.0,
      ));
    }

    return SplitCalculationResult.success(splits);
  }

  /// Validates and records exact amounts per member.
  static SplitCalculationResult calculateExactSplit({
    required double totalAmount,
    required Map<String, double> amounts,
  }) {
    if (amounts.isEmpty) {
      return SplitCalculationResult.error('No member amounts provided.');
    }
    if (totalAmount <= 0) {
      return SplitCalculationResult.error('Amount must be greater than zero.');
    }

    double sum = 0.0;
    for (final amt in amounts.values) {
      if (amt < 0) {
        return SplitCalculationResult.error('Amounts cannot be negative.');
      }
      sum += amt;
    }

    final totalCents = (totalAmount * 100).round();
    final sumCents = (sum * 100).round();

    if (totalCents != sumCents) {
      final diff = (totalAmount - sum).abs();
      final diffStr = diff.toStringAsFixed(2);
      if (sumCents < totalCents) {
        return SplitCalculationResult.error('The amounts sum to \$${sum.toStringAsFixed(2)}. Need \$$diffStr more.');
      } else {
        return SplitCalculationResult.error('The amounts sum to \$${sum.toStringAsFixed(2)}. Over by \$$diffStr.');
      }
    }

    final splits = amounts.entries.map((e) {
      return ExpenseSplit(
        memberId: e.key,
        amount: (e.value * 100).round() / 100.0,
      );
    }).toList();

    return SplitCalculationResult.success(splits);
  }

  /// Calculates splits based on percentages (sum must be 100%).
  static SplitCalculationResult calculatePercentageSplit({
    required double totalAmount,
    required Map<String, double> percentages,
  }) {
    if (percentages.isEmpty) {
      return SplitCalculationResult.error('No percentages specified.');
    }
    if (totalAmount <= 0) {
      return SplitCalculationResult.error('Amount must be greater than zero.');
    }

    double totalPct = 0.0;
    for (final pct in percentages.values) {
      if (pct < 0) {
        return SplitCalculationResult.error('Percentages cannot be negative.');
      }
      totalPct += pct;
    }

    if ((totalPct - 100.0).abs() > 0.05) {
      return SplitCalculationResult.error(
        'Percentages must sum to 100% (currently ${totalPct.toStringAsFixed(1)}%).',
      );
    }

    final totalCents = (totalAmount * 100).round();
    final splits = <ExpenseSplit>[];
    int allocatedCents = 0;
    final entries = percentages.entries.toList();

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      int cents;
      if (i == entries.length - 1) {
        // Last member gets the remaining cents to avoid 1-cent discrepancy
        cents = totalCents - allocatedCents;
      } else {
        cents = ((entry.value / 100.0) * totalCents).round();
        allocatedCents += cents;
      }
      splits.add(ExpenseSplit(
        memberId: entry.key,
        amount: cents / 100.0,
        percentage: entry.value,
      ));
    }

    return SplitCalculationResult.success(splits);
  }

  /// Calculates splits based on shares (proportional ratio).
  static SplitCalculationResult calculateSharesSplit({
    required double totalAmount,
    required Map<String, int> shares,
  }) {
    if (shares.isEmpty) {
      return SplitCalculationResult.error('No shares specified.');
    }
    if (totalAmount <= 0) {
      return SplitCalculationResult.error('Amount must be greater than zero.');
    }

    int totalShares = 0;
    for (final s in shares.values) {
      if (s < 0) {
        return SplitCalculationResult.error('Shares cannot be negative.');
      }
      totalShares += s;
    }

    if (totalShares <= 0) {
      return SplitCalculationResult.error('Total shares must be at least 1.');
    }

    final totalCents = (totalAmount * 100).round();
    final splits = <ExpenseSplit>[];
    int allocatedCents = 0;
    final entries = shares.entries.toList();

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      int cents;
      if (i == entries.length - 1) {
        cents = totalCents - allocatedCents;
      } else {
        cents = ((entry.value / totalShares) * totalCents).round();
        allocatedCents += cents;
      }
      splits.add(ExpenseSplit(
        memberId: entry.key,
        amount: cents / 100.0,
        shares: entry.value,
      ));
    }

    return SplitCalculationResult.success(splits);
  }
}

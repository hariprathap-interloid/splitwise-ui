import 'package:flutter_test/flutter_test.dart';
import 'package:splitwise_app/models/expense.dart';
import 'package:splitwise_app/models/settlement.dart';
import 'package:splitwise_app/utils/debt_simplifier.dart';

void main() {
  group('DebtSimplifier - Net Balances', () {
    test('calculates correct net balances for a simple equal expense', () {
      final expense = Expense(
        id: '1',
        title: 'Dinner',
        amount: 60.0,
        paidByMemberId: 'alice',
        splits: [
          const ExpenseSplit(memberId: 'alice', amount: 20.0),
          const ExpenseSplit(memberId: 'bob', amount: 20.0),
          const ExpenseSplit(memberId: 'charlie', amount: 20.0),
        ],
        date: DateTime.now(),
      );

      final balances = DebtSimplifier.calculateNetBalances(
        expenses: [expense],
        settlements: [],
      );

      // Alice paid 60 and owes 20 => net +40
      // Bob owes 20 => net -20
      // Charlie owes 20 => net -20
      expect(balances['alice'], equals(40.0));
      expect(balances['bob'], equals(-20.0));
      expect(balances['charlie'], equals(-20.0));
    });

    test('incorporates settlements accurately', () {
      final expense = Expense(
        id: '1',
        title: 'Dinner',
        amount: 40.0,
        paidByMemberId: 'alice',
        splits: [
          const ExpenseSplit(memberId: 'alice', amount: 20.0),
          const ExpenseSplit(memberId: 'bob', amount: 20.0),
        ],
        date: DateTime.now(),
      );

      final settlement = Settlement(
        id: 's1',
        payerId: 'bob',
        receiverId: 'alice',
        amount: 20.0,
        date: DateTime.now(),
      );

      final balances = DebtSimplifier.calculateNetBalances(
        expenses: [expense],
        settlements: [settlement],
      );

      expect(balances['alice'], equals(0.0));
      expect(balances['bob'], equals(0.0));
    });
  });

  group('DebtSimplifier - Min-Cash-Flow Simplification', () {
    test('simplifies circular 3-way debt: A owes B \$10, B owes C \$10 => A owes C \$10', () {
      // 1: B paid $10 for A
      final exp1 = Expense(
        id: 'e1',
        title: 'Coffee',
        amount: 10.0,
        paidByMemberId: 'B',
        splits: [const ExpenseSplit(memberId: 'A', amount: 10.0)],
        date: DateTime.now(),
      );
      // 2: C paid $10 for B
      final exp2 = Expense(
        id: 'e2',
        title: 'Snack',
        amount: 10.0,
        paidByMemberId: 'C',
        splits: [const ExpenseSplit(memberId: 'B', amount: 10.0)],
        date: DateTime.now(),
      );

      // Raw debts: A owes B $10, B owes C $10.
      // Net balances: A is -10, B is 0 (+10 - 10), C is +10.
      // Simplified: Single transaction: A pays C $10!
      final debts = DebtSimplifier.simplifyDebts(
        expenses: [exp1, exp2],
        settlements: [],
      );

      expect(debts.length, equals(1));
      expect(debts.first.fromMemberId, equals('A'));
      expect(debts.first.toMemberId, equals('C'));
      expect(debts.first.amount, equals(10.0));
    });
  });
}

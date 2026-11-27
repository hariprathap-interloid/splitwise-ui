import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitwise_app/models/expense.dart';
import 'package:splitwise_app/models/group.dart';
import 'package:splitwise_app/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AppState Tests', () {
    test('initializes with seed data correctly', () async {
      final appState = AppState();
      await appState.init();

      expect(appState.members.isNotEmpty, isTrue);
      expect(appState.groups.length, equals(2));
      expect(appState.expenses.length, equals(6));
      expect(appState.settlements.length, equals(1));
      expect(appState.currentUser.id, equals('user_alex'));
    });

    test('calculates correct net balances and simplified debts for seeded data', () async {
      final appState = AppState();
      await appState.init();

      // Alex paid 400 (villa) + 200 (scuba) + 60 (wifi) = 660
      // Alex share owed: 100 + 30 + 80 + 15 + 20 + 15 = 260
      // Alex received 50 from Bob settlement: -50
      // Net for Alex should be 660 - 260 - 50 = +350.0
      expect(appState.totalNetBalance, equals(350.0));
      expect(appState.totalYouAreOwed, equals(350.0));
      expect(appState.totalYouOwe, equals(0.0));
    });

    test('adding an expense updates state and persists', () async {
      final appState = AppState();
      await appState.init();

      final initialCount = appState.expenses.length;
      final newExpense = Expense(
        id: 'test_exp_new',
        groupId: 'group_goa',
        title: 'Taxi Ride',
        amount: 40.0,
        paidByMemberId: 'user_bob',
        splitType: SplitType.equal,
        splits: const [
          ExpenseSplit(memberId: 'user_alex', amount: 20.0),
          ExpenseSplit(memberId: 'user_bob', amount: 20.0),
        ],
        date: DateTime.now(),
      );

      await appState.addExpense(newExpense);
      expect(appState.expenses.length, equals(initialCount + 1));
      expect(appState.expenses.first.title, equals('Taxi Ride'));

      // Alex now owes $20 for taxi, so net balance decreases by 20: 350 - 20 = 330.0
      expect(appState.totalNetBalance, equals(330.0));
    });

    test('creates new group with current user automatically included', () async {
      final appState = AppState();
      await appState.init();

      final group = await appState.createGroup(
        name: 'Weekend Trek',
        category: GroupCategory.trip,
        memberIds: ['user_alice', 'user_diana'],
      );

      expect(group.memberIds.contains('user_alex'), isTrue);
      expect(appState.groups.any((g) => g.id == group.id), isTrue);
    });
  });
}

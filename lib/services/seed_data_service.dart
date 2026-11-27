import '../models/member.dart';
import '../models/group.dart';
import '../models/expense.dart';
import '../models/settlement.dart';

class SeedDataService {
  static const String currentUserId = 'user_alex';

  static List<Member> getInitialMembers() {
    return const [
      Member(
        id: 'user_alex',
        name: 'You (Alex)',
        email: 'alex@example.com',
        colorValue: 0xFF1CC29F, // Splitwise Emerald
        isCurrentUser: true,
      ),
      Member(
        id: 'user_alice',
        name: 'Alice Smith',
        email: 'alice@example.com',
        colorValue: 0xFF9C27B0, // Purple
        isCurrentUser: false,
      ),
      Member(
        id: 'user_bob',
        name: 'Bob Johnson',
        email: 'bob@example.com',
        colorValue: 0xFFFF5722, // Deep Orange
        isCurrentUser: false,
      ),
      Member(
        id: 'user_charlie',
        name: 'Charlie Davis',
        email: 'charlie@example.com',
        colorValue: 0xFF2196F3, // Blue
        isCurrentUser: false,
      ),
      Member(
        id: 'user_diana',
        name: 'Diana Prince',
        email: 'diana@example.com',
        colorValue: 0xFFE91E63, // Pink
        isCurrentUser: false,
      ),
    ];
  }

  static List<Group> getInitialGroups() {
    final now = DateTime.now();
    return [
      Group(
        id: 'group_goa',
        name: 'Goa Weekend Trip 🏖️',
        category: GroupCategory.trip,
        memberIds: const ['user_alex', 'user_alice', 'user_bob', 'user_charlie'],
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Group(
        id: 'group_apt',
        name: 'Apartment 4B 🏠',
        category: GroupCategory.home,
        memberIds: const ['user_alex', 'user_bob', 'user_charlie'],
        createdAt: now.subtract(const Duration(days: 20)),
      ),
    ];
  }

  static List<Expense> getInitialExpenses() {
    final now = DateTime.now();
    return [
      // 1. Goa Resort Villa — Alice paid, Alex owes his share
      Expense(
        id: 'exp_1',
        groupId: 'group_goa',
        title: 'Beach Resort Villa Booking',
        amount: 400.0,
        paidByMemberId: 'user_alice',
        splitType: SplitType.equal,
        splits: const [
          ExpenseSplit(memberId: 'user_alex', amount: 100.0),
          ExpenseSplit(memberId: 'user_alice', amount: 100.0),
          ExpenseSplit(memberId: 'user_bob', amount: 100.0),
          ExpenseSplit(memberId: 'user_charlie', amount: 100.0),
        ],
        category: 'Lodging',
        date: now.subtract(const Duration(days: 4, hours: 3)),
        note: '3 nights stay near Anjuna beach',
      ),
      // 2. Beach Shack Seafood Dinner — Bob paid, Alex owes his share
      Expense(
        id: 'exp_2',
        groupId: 'group_goa',
        title: 'Sunset Shack Seafood Dinner',
        amount: 120.0,
        paidByMemberId: 'user_bob',
        splitType: SplitType.equal,
        splits: const [
          ExpenseSplit(memberId: 'user_alex', amount: 30.0),
          ExpenseSplit(memberId: 'user_alice', amount: 30.0),
          ExpenseSplit(memberId: 'user_bob', amount: 30.0),
          ExpenseSplit(memberId: 'user_charlie', amount: 30.0),
        ],
        category: 'Food',
        date: now.subtract(const Duration(days: 3, hours: 5)),
        note: 'Lobster, curries & drinks',
      ),
      // 3. Scuba Diving — Alex paid, Alice & Bob owe him (Alex gets money here)
      Expense(
        id: 'exp_3',
        groupId: 'group_goa',
        title: 'Scuba Diving & Watersports',
        amount: 200.0,
        paidByMemberId: 'user_alex',
        splitType: SplitType.percentage,
        splits: const [
          ExpenseSplit(memberId: 'user_alex', amount: 80.0, percentage: 40.0),
          ExpenseSplit(memberId: 'user_alice', amount: 60.0, percentage: 30.0),
          ExpenseSplit(memberId: 'user_bob', amount: 60.0, percentage: 30.0),
        ],
        category: 'Entertainment',
        date: now.subtract(const Duration(days: 2, hours: 7)),
        note: 'Charlie did not participate',
      ),
      // 4. Highway Tolls — Charlie paid, Alex owes his share
      Expense(
        id: 'exp_4',
        groupId: 'group_goa',
        title: 'Highway Tolls & Rental Fuel',
        amount: 60.0,
        paidByMemberId: 'user_charlie',
        splitType: SplitType.equal,
        splits: const [
          ExpenseSplit(memberId: 'user_alex', amount: 15.0),
          ExpenseSplit(memberId: 'user_alice', amount: 15.0),
          ExpenseSplit(memberId: 'user_bob', amount: 15.0),
          ExpenseSplit(memberId: 'user_charlie', amount: 15.0),
        ],
        category: 'Transport',
        date: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      // 5. Apartment WiFi — Bob paid, Alex owes his share
      Expense(
        id: 'exp_5',
        groupId: 'group_apt',
        title: 'High-Speed Fiber Internet Bill',
        amount: 60.0,
        paidByMemberId: 'user_bob',
        splitType: SplitType.equal,
        splits: const [
          ExpenseSplit(memberId: 'user_alex', amount: 20.0),
          ExpenseSplit(memberId: 'user_bob', amount: 20.0),
          ExpenseSplit(memberId: 'user_charlie', amount: 20.0),
        ],
        category: 'Utilities',
        date: now.subtract(const Duration(days: 10)),
        note: '300 Mbps monthly plan',
      ),
      // 6. Apartment Groceries — Alex paid, Bob & Charlie owe him (Alex gets money)
      Expense(
        id: 'exp_6',
        groupId: 'group_apt',
        title: 'Monthly Cleaning & Kitchen Supplies',
        amount: 45.0,
        paidByMemberId: 'user_alex',
        splitType: SplitType.equal,
        splits: const [
          ExpenseSplit(memberId: 'user_alex', amount: 15.0),
          ExpenseSplit(memberId: 'user_bob', amount: 15.0),
          ExpenseSplit(memberId: 'user_charlie', amount: 15.0),
        ],
        category: 'Groceries',
        date: now.subtract(const Duration(days: 6)),
      ),
    ];
  }

  static List<Settlement> getInitialSettlements() {
    final now = DateTime.now();
    return [
      Settlement(
        id: 'settle_1',
        groupId: 'group_goa',
        payerId: 'user_alex',
        receiverId: 'user_alice',
        amount: 50.0,
        date: now.subtract(const Duration(days: 2)),
        note: 'Partial payment for resort booking',
      ),
    ];
  }
}

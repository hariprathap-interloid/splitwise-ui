import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/member.dart';
import '../models/group.dart';
import '../models/expense.dart';
import '../models/settlement.dart';

class StorageData {
  final List<Member> members;
  final List<Group> groups;
  final List<Expense> expenses;
  final List<Settlement> settlements;
  final String? activeUserEmail;
  final bool isLoggedIn;

  const StorageData({
    required this.members,
    required this.groups,
    required this.expenses,
    required this.settlements,
    this.activeUserEmail,
    this.isLoggedIn = true,
  });
}

class StorageService {
  static const _keyMembers = 'splitwise_members_v1';
  static const _keyGroups = 'splitwise_groups_v1';
  static const _keyExpenses = 'splitwise_expenses_v1';
  static const _keySettlements = 'splitwise_settlements_v1';
  static const _keyActiveUser = 'splitwise_active_user_v1';
  static const _keyIsLoggedIn = 'splitwise_logged_in_v1';

  Future<StorageData?> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final membersJson = prefs.getString(_keyMembers);
      final groupsJson = prefs.getString(_keyGroups);
      final expensesJson = prefs.getString(_keyExpenses);
      final settlementsJson = prefs.getString(_keySettlements);
      final activeUserEmail = prefs.getString(_keyActiveUser);
      final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? true;

      if (membersJson == null || groupsJson == null) {
        return null;
      }

      final membersList = (jsonDecode(membersJson) as List)
          .map((e) => Member.fromMap(e as Map<String, dynamic>))
          .toList();

      final groupsList = (jsonDecode(groupsJson) as List)
          .map((e) => Group.fromMap(e as Map<String, dynamic>))
          .toList();

      final expensesList = expensesJson != null
          ? (jsonDecode(expensesJson) as List)
              .map((e) => Expense.fromMap(e as Map<String, dynamic>))
              .toList()
          : <Expense>[];

      final settlementsList = settlementsJson != null
          ? (jsonDecode(settlementsJson) as List)
              .map((e) => Settlement.fromMap(e as Map<String, dynamic>))
              .toList()
          : <Settlement>[];

      return StorageData(
        members: membersList,
        groups: groupsList,
        expenses: expensesList,
        settlements: settlementsList,
        activeUserEmail: activeUserEmail,
        isLoggedIn: isLoggedIn,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> saveData({
    required List<Member> members,
    required List<Group> groups,
    required List<Expense> expenses,
    required List<Settlement> settlements,
    String? activeUserEmail,
    bool isLoggedIn = true,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _keyMembers,
        jsonEncode(members.map((m) => m.toMap()).toList()),
      );
      await prefs.setString(
        _keyGroups,
        jsonEncode(groups.map((g) => g.toMap()).toList()),
      );
      await prefs.setString(
        _keyExpenses,
        jsonEncode(expenses.map((e) => e.toMap()).toList()),
      );
      await prefs.setString(
        _keySettlements,
        jsonEncode(settlements.map((s) => s.toMap()).toList()),
      );
      if (activeUserEmail != null) {
        await prefs.setString(_keyActiveUser, activeUserEmail);
      }
      await prefs.setBool(_keyIsLoggedIn, isLoggedIn);
    } catch (_) {}
  }

  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyMembers);
      await prefs.remove(_keyGroups);
      await prefs.remove(_keyExpenses);
      await prefs.remove(_keySettlements);
      await prefs.remove(_keyActiveUser);
      await prefs.remove(_keyIsLoggedIn);
    } catch (_) {}
  }
}

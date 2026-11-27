import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/member.dart';
import '../models/group.dart';
import '../models/expense.dart';
import '../models/settlement.dart';
import '../services/storage_service.dart';
import '../services/seed_data_service.dart';
import '../utils/debt_simplifier.dart';

enum ActivityType {
  expenseAdded,
  settlementRecorded,
}

class ActivityItem {
  final String id;
  final ActivityType type;
  final String title;
  final double amount;
  final String? groupName;
  final String subtitle;
  final DateTime date;

  const ActivityItem({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    this.groupName,
    required this.subtitle,
    required this.date,
  });
}

class AppState extends ChangeNotifier {
  final StorageService _storageService;
  final _uuid = const Uuid();

  List<Member> _members = [];
  List<Group> _groups = [];
  List<Expense> _expenses = [];
  List<Settlement> _settlements = [];
  bool _isLoading = true;
  bool _isLoggedIn = true;
  String? _activeUserEmail;

  AppState({StorageService? storageService})
      : _storageService = storageService ?? StorageService() {
    init();
  }

  // Getters
  List<Member> get members => List.unmodifiable(_members);
  List<Group> get groups => List.unmodifiable(_groups);
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<Settlement> get settlements => List.unmodifiable(_settlements);
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;

  Member get currentUser {
    if (_activeUserEmail != null) {
      final found = _members.where(
        (m) => m.email.toLowerCase() == _activeUserEmail!.toLowerCase(),
      );
      if (found.isNotEmpty) return found.first;
    }
    return _members.firstWhere(
      (m) => m.isCurrentUser,
      orElse: () => _members.isNotEmpty
          ? _members.first
          : const Member(id: 'self', name: 'You', isCurrentUser: true),
    );
  }

  Member? getMember(String id) {
    try {
      return _members.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  Group? getGroup(String id) {
    try {
      return _groups.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Expense> getGroupExpenses(String groupId) {
    final list = _expenses.where((e) => e.groupId == groupId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<Settlement> getGroupSettlements(String groupId) {
    final list = _settlements.where((s) => s.groupId == groupId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Map<String, double> getGroupBalances(String groupId) {
    final group = getGroup(groupId);
    final groupExpenses = _expenses.where((e) => e.groupId == groupId).toList();
    final groupSettlements = _settlements.where((s) => s.groupId == groupId).toList();

    return DebtSimplifier.calculateNetBalances(
      expenses: groupExpenses,
      settlements: groupSettlements,
      candidateMemberIds: group?.memberIds,
    );
  }

  List<SimplifiedDebt> getGroupSimplifiedDebts(String groupId) {
    final group = getGroup(groupId);
    final groupExpenses = _expenses.where((e) => e.groupId == groupId).toList();
    final groupSettlements = _settlements.where((s) => s.groupId == groupId).toList();

    return DebtSimplifier.simplifyDebts(
      expenses: groupExpenses,
      settlements: groupSettlements,
      candidateMemberIds: group?.memberIds,
    );
  }

  Map<String, double> getOverallBalances() {
    return DebtSimplifier.calculateNetBalances(
      expenses: _expenses,
      settlements: _settlements,
      candidateMemberIds: _members.map((m) => m.id).toList(),
    );
  }

  List<SimplifiedDebt> getOverallSimplifiedDebts() {
    return DebtSimplifier.simplifyDebts(
      expenses: _expenses,
      settlements: _settlements,
      candidateMemberIds: _members.map((m) => m.id).toList(),
    );
  }

  /// Total money coming to currentUser (Clear replacement for "You are owed")
  double get totalYouGet {
    final debts = getOverallSimplifiedDebts();
    return debts
        .where((d) => d.toMemberId == currentUser.id)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  /// Total money currentUser needs to pay (Clear replacement for "You owe")
  double get totalYouPay {
    final debts = getOverallSimplifiedDebts();
    return debts
        .where((d) => d.fromMemberId == currentUser.id)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  // Compatibility aliases
  double get totalYouAreOwed => totalYouGet;
  double get totalYouOwe => totalYouPay;

  /// Net total balance for currentUser
  double get totalNetBalance {
    final balances = getOverallBalances();
    return balances[currentUser.id] ?? 0.0;
  }

  /// Chronological audit trail of expenses and settlements
  List<ActivityItem> get recentActivity {
    final items = <ActivityItem>[];

    for (final exp in _expenses) {
      final payer = getMember(exp.paidByMemberId)?.name ?? 'Unknown';
      final group = exp.groupId != null ? getGroup(exp.groupId!)?.name : null;
      items.add(ActivityItem(
        id: exp.id,
        type: ActivityType.expenseAdded,
        title: exp.title,
        amount: exp.amount,
        groupName: group,
        subtitle: 'Paid by $payer',
        date: exp.date,
      ));
    }

    for (final st in _settlements) {
      final payer = getMember(st.payerId)?.name ?? 'Unknown';
      final receiver = getMember(st.receiverId)?.name ?? 'Unknown';
      final group = st.groupId != null ? getGroup(st.groupId!)?.name : null;
      items.add(ActivityItem(
        id: st.id,
        type: ActivityType.settlementRecorded,
        title: '$payer paid $receiver',
        amount: st.amount,
        groupName: group,
        subtitle: st.note?.isNotEmpty == true ? st.note! : 'Payment settled',
        date: st.date,
      ));
    }

    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  // Lifecycle
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    final data = await _storageService.loadData();
    if (data != null && data.members.isNotEmpty) {
      _members = data.members;
      _groups = data.groups;
      _expenses = data.expenses;
      _settlements = data.settlements;
      _activeUserEmail = data.activeUserEmail ?? 'alex@example.com';
      _isLoggedIn = data.isLoggedIn;
    } else {
      // Seed with initial demo dataset
      _members = SeedDataService.getInitialMembers();
      _groups = SeedDataService.getInitialGroups();
      _expenses = SeedDataService.getInitialExpenses();
      _settlements = SeedDataService.getInitialSettlements();
      _activeUserEmail = 'alex@example.com';
      _isLoggedIn = true;
      await _persist();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loginWithEmail(String email, {String? name}) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;

    _activeUserEmail = trimmed;
    _isLoggedIn = true;

    // Check if user already exists
    final existingIdx = _members.indexWhere(
      (m) => m.email.toLowerCase() == trimmed.toLowerCase(),
    );

    if (existingIdx != -1) {
      // Mark as current user
      _members = _members.map((m) {
        return m.copyWith(isCurrentUser: m.email.toLowerCase() == trimmed.toLowerCase());
      }).toList();
    } else {
      // Create new member
      final displayName = name?.trim().isNotEmpty == true
          ? name!.trim()
          : trimmed.split('@').first;

      final newMember = Member(
        id: 'user_${_uuid.v4().substring(0, 8)}',
        name: displayName,
        email: trimmed,
        colorValue: 0xFF10B981, // Emerald Green
        isCurrentUser: true,
      );

      _members = _members.map((m) => m.copyWith(isCurrentUser: false)).toList();
      _members.insert(0, newMember);
    }

    await _persist();
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    await _persist();
    notifyListeners();
  }

  Future<void> resetToDemoData() async {
    _isLoading = true;
    notifyListeners();

    await _storageService.clearAll();
    _members = SeedDataService.getInitialMembers();
    _groups = SeedDataService.getInitialGroups();
    _expenses = SeedDataService.getInitialExpenses();
    _settlements = SeedDataService.getInitialSettlements();
    _activeUserEmail = 'alex@example.com';
    _isLoggedIn = true;
    await _persist();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    _expenses.insert(0, expense);
    await _persist();
    notifyListeners();
  }

  Future<void> deleteExpense(String expenseId) async {
    _expenses.removeWhere((e) => e.id == expenseId);
    await _persist();
    notifyListeners();
  }

  Future<void> addSettlement(Settlement settlement) async {
    _settlements.insert(0, settlement);
    await _persist();
    notifyListeners();
  }

  Future<Group> createGroup({
    required String name,
    required GroupCategory category,
    required List<String> memberIds,
  }) async {
    final currentId = currentUser.id;
    final ids = List<String>.from(memberIds);
    if (!ids.contains(currentId)) {
      ids.insert(0, currentId);
    }

    final group = Group(
      id: 'group_${_uuid.v4().substring(0, 8)}',
      name: name,
      category: category,
      memberIds: ids,
      createdAt: DateTime.now(),
    );

    _groups.add(group);
    await _persist();
    notifyListeners();
    return group;
  }

  Future<Member> addMember({
    required String name,
    required String email,
  }) async {
    final colors = [
      0xFFE91E63,
      0xFF9C27B0,
      0xFF673AB7,
      0xFF3F51B5,
      0xFF2196F3,
      0xFF009688,
      0xFF4CAF50,
      0xFFFF9800,
      0xFFFF5722,
    ];
    final color = colors[Random().nextInt(colors.length)];

    final member = Member(
      id: 'user_${_uuid.v4().substring(0, 8)}',
      name: name,
      email: email,
      colorValue: color,
      isCurrentUser: false,
    );

    _members.add(member);
    await _persist();
    notifyListeners();
    return member;
  }

  Future<void> _persist() async {
    await _storageService.saveData(
      members: _members,
      groups: _groups,
      expenses: _expenses,
      settlements: _settlements,
      activeUserEmail: _activeUserEmail,
      isLoggedIn: _isLoggedIn,
    );
  }
}

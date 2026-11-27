import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/expense.dart';
import '../../state/app_state.dart';
import '../../utils/currency_formatter.dart';
import '../expenses/add_expense_screen.dart';
import '../expenses/expense_detail_screen.dart';
import '../settlements/settle_up_dialog.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final group = appState.getGroup(widget.groupId);

    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Group')),
        body: const Center(child: Text('Group not found.')),
      );
    }

    final expenses = appState.getGroupExpenses(widget.groupId);
    final settlements = appState.getGroupSettlements(widget.groupId);
    final balances = appState.getGroupBalances(widget.groupId);
    final simplifiedDebts = appState.getGroupSimplifiedDebts(widget.groupId);
    final totalSpent = expenses.fold(0.0, (sum, e) => sum + e.amount);

    final currentUserId = appState.currentUser.id;
    final userNetInGroup = balances[currentUserId] ?? 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(group.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.send_rounded, size: 16, color: Color(0xFF10B981)),
                  SizedBox(width: 4),
                  Text('Pay', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ),
            tooltip: 'Record Payment',
            onPressed: () => _openSettleUp(context, widget.groupId),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF10B981),
          labelColor: const Color(0xFF10B981),
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Bills'),
            Tab(text: 'Who Pays Who'),
            Tab(text: 'Spending'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Clear Group Summary Banner
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Group Cost', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(totalSpent),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: userNetInGroup > 0.01
                        ? const Color(0xFFECFDF5)
                        : userNetInGroup < -0.01
                            ? const Color(0xFFFFF1F2)
                            : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        userNetInGroup >= 0 ? 'You Get' : 'You Pay',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: userNetInGroup > 0.01
                              ? const Color(0xFF065F46)
                              : userNetInGroup < -0.01
                                  ? const Color(0xFF9F1239)
                                  : const Color(0xFF475569),
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(userNetInGroup),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: userNetInGroup > 0.01
                              ? const Color(0xFF059669)
                              : userNetInGroup < -0.01
                                  ? const Color(0xFFE11D48)
                                  : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildExpensesTab(context, appState, expenses, settlements),
                _buildBalancesTab(context, appState, balances, simplifiedDebts),
                _buildTotalsTab(appState, group.memberIds, expenses),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF10B981),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
        label: const Text('Add Bill', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddExpenseScreen(preselectedGroupId: widget.groupId),
            ),
          );
        },
      ),
    );
  }

  Widget _buildExpensesTab(
    BuildContext context,
    AppState appState,
    List<Expense> expenses,
    dynamic settlements,
  ) {
    if (expenses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🧾', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text('No bills in this group yet.', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddExpenseScreen(preselectedGroupId: widget.groupId),
                  ),
                );
              },
              child: const Text('Add the first bill'),
            ),
          ],
        ),
      );
    }

    final currentUserId = appState.currentUser.id;

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80, top: 4),
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final exp = expenses[index];
        final payer = appState.getMember(exp.paidByMemberId);
        final isPayer = exp.paidByMemberId == currentUserId;

        double yourShare = 0.0;
        final mySplit = exp.splits.where((s) => s.memberId == currentUserId);
        if (mySplit.isNotEmpty) {
          yourShare = mySplit.first.amount;
        }

        String impactLabel;
        Color impactBg;
        Color impactColor;

        if (isPayer) {
          final lent = exp.amount - yourShare;
          if (lent > 0) {
            impactLabel = 'You get\n${CurrencyFormatter.format(lent)}';
            impactBg = const Color(0xFFECFDF5);
            impactColor = const Color(0xFF059669);
          } else {
            impactLabel = 'You paid\nfor self';
            impactBg = const Color(0xFFF1F5F9);
            impactColor = const Color(0xFF64748B);
          }
        } else if (yourShare > 0) {
          impactLabel = 'You pay\n${CurrencyFormatter.format(yourShare)}';
          impactBg = const Color(0xFFFFF1F2);
          impactColor = const Color(0xFFE11D48);
        } else {
          impactLabel = 'Not involved';
          impactBg = const Color(0xFFF1F5F9);
          impactColor = const Color(0xFF64748B);
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_getCategoryIcon(exp.category), color: const Color(0xFF059669), size: 22),
            ),
            title: Text(exp.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            subtitle: Text(
              '${payer != null ? (isPayer ? 'You' : payer.name) : 'Someone'} paid ${CurrencyFormatter.format(exp.amount)} • ${CurrencyFormatter.formatDate(exp.date)}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: impactBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                impactLabel,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: impactColor),
              ),
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ExpenseDetailScreen(expenseId: exp.id),
                ),
              );
            },
          ),
        ),
      );
      },
    );
  }

  /// Visual representation of simplified debts:
  /// Avatar A ───── $Amount ─────▶ Avatar B
  /// So intuitive that anyone can understand who pays whom!
  Widget _buildBalancesTab(
    BuildContext context,
    AppState appState,
    Map<String, double> balances,
    List<dynamic> simplifiedDebts,
  ) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 80, top: 4, left: 16, right: 16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Who Pays Who (Simplified)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Zero Math Needed',
                style: TextStyle(color: Color(0xFF059669), fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'All debts combined into the fewest payments possible.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
        const SizedBox(height: 12),

        if (simplifiedDebts.isEmpty)
          Container(
            padding: const EdgeInsets.all(28.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Center(
              child: Text(
                '🎉 All Settled Up!\nNobody owes anyone anything in this group.',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF059669), fontSize: 15),
              ),
            ),
          )
        else
          ...simplifiedDebts.map((debt) {
            final fromMember = appState.getMember(debt.fromMemberId);
            final toMember = appState.getMember(debt.toMemberId);
            final isYouFrom = debt.fromMemberId == appState.currentUser.id;
            final isYouTo = debt.toMemberId == appState.currentUser.id;

            final fromName = isYouFrom ? 'You' : (fromMember?.name ?? 'Friend');
            final toName = isYouTo ? 'You' : (toMember?.name ?? 'Friend');

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isYouFrom
                      ? const Color(0xFFF43F5E).withValues(alpha: 0.4)
                      : const Color(0xFFE2E8F0),
                  width: isYouFrom ? 1.5 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                children: [
                  // Visual Flow Row
                  Row(
                    children: [
                      // Payer Avatar + Name
                      Column(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: fromMember != null ? Color(fromMember.colorValue) : Colors.grey,
                            child: Text(
                              fromName[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            fromName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isYouFrom ? FontWeight.w800 : FontWeight.bold,
                              color: isYouFrom ? const Color(0xFFE11D48) : const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),

                      // Connecting Arrow with Amount
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Column(
                            children: [
                              Text(
                                CurrencyFormatter.format(debt.amount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Expanded(child: Container(height: 2, color: const Color(0xFFCBD5E1))),
                                  const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFF64748B)),
                                ],
                              ),
                              const SizedBox(height: 2),
                              const Text('pays to', style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                            ],
                          ),
                        ),
                      ),

                      // Receiver Avatar + Name
                      Column(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: toMember != null ? Color(toMember.colorValue) : Colors.grey,
                            child: Text(
                              toName[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            toName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isYouTo ? FontWeight.w800 : FontWeight.bold,
                              color: isYouTo ? const Color(0xFF059669) : const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(width: 14),

                      // Action Button
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => SettleUpDialog(
                              initialPayerId: debt.fromMemberId,
                              initialReceiverId: debt.toMemberId,
                              initialAmount: debt.amount,
                              initialGroupId: widget.groupId,
                            ),
                          );
                        },
                        child: const Text('Pay', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

        const SizedBox(height: 20),
        const Text(
          'Personal Balance in Group',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: balances.entries.map((entry) {
              final member = appState.getMember(entry.key);
              final isCurrentUser = entry.key == appState.currentUser.id;
              final bal = entry.value;

              String label;
              Color labelColor;
              if (bal > 0.009) {
                label = 'Gets ${CurrencyFormatter.format(bal)}';
                labelColor = const Color(0xFF059669);
              } else if (bal < -0.009) {
                label = 'Pays ${CurrencyFormatter.format(bal)}';
                labelColor = const Color(0xFFE11D48);
              } else {
                label = 'Settled up';
                labelColor = const Color(0xFF64748B);
              }

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: member != null ? Color(member.colorValue) : Colors.grey,
                  child: Text(
                    member != null && member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(
                  isCurrentUser ? 'You (${member?.name ?? ''})' : (member?.name ?? 'Friend'),
                  style: TextStyle(fontWeight: isCurrentUser ? FontWeight.w800 : FontWeight.bold, fontSize: 14),
                ),
                trailing: Text(
                  label,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: labelColor),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalsTab(AppState appState, List<String> memberIds, List<Expense> expenses) {
    final paidMap = <String, double>{};
    final shareMap = <String, double>{};

    for (final id in memberIds) {
      paidMap[id] = 0.0;
      shareMap[id] = 0.0;
    }

    for (final exp in expenses) {
      paidMap[exp.paidByMemberId] = (paidMap[exp.paidByMemberId] ?? 0.0) + exp.amount;
      for (final s in exp.splits) {
        shareMap[s.memberId] = (shareMap[s.memberId] ?? 0.0) + s.amount;
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 80, top: 12, left: 16, right: 16),
      children: [
        const Text('Spending Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        const SizedBox(height: 12),
        ...memberIds.map((id) {
          final member = appState.getMember(id);
          final paid = paidMap[id] ?? 0.0;
          final share = shareMap[id] ?? 0.0;
          final isCurrentUser = id == appState.currentUser.id;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCurrentUser ? 'You (${member?.name ?? ''})' : (member?.name ?? 'Friend'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isCurrentUser ? const Color(0xFF059669) : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Paid up front: ${CurrencyFormatter.format(paid)}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                    Text('Total eaten/used: ${CurrencyFormatter.format(share)}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _openSettleUp(BuildContext context, String groupId) {
    showDialog(
      context: context,
      builder: (_) => SettleUpDialog(initialGroupId: groupId),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'lodging':
        return Icons.hotel;
      case 'entertainment':
        return Icons.movie;
      case 'utilities':
        return Icons.electrical_services;
      case 'groceries':
        return Icons.shopping_basket;
      default:
        return Icons.receipt_long;
    }
  }
}

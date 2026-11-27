import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group.dart';
import '../../state/app_state.dart';
import '../../utils/currency_formatter.dart';
import 'groups/group_detail_screen.dart';
import 'groups/create_group_dialog.dart';
import 'expenses/add_expense_screen.dart';
import 'settlements/settle_up_dialog.dart';
import 'activity/activity_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    if (appState.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF10B981)),
        ),
      );
    }

    final user = appState.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text('💸', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 10),
            const Text(
              'Splitwise',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: -0.3),
            ),
          ],
        ),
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
                  Text(
                    'Pay',
                    style: TextStyle(
                      color: Color(0xFF10B981),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            tooltip: 'Record Payment',
            onPressed: () => showDialog(
              context: context,
              builder: (_) => const SettleUpDialog(),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Account Menu',
            offset: const Offset(0, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onSelected: (val) {
              if (val == 'reset') {
                _confirmResetDemo(context, appState);
              } else if (val == 'logout') {
                appState.logout();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    Text(user.email, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    const Divider(),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.restart_alt, size: 18, color: Colors.grey),
                    SizedBox(width: 10),
                    Text('Reset Demo Bills'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18, color: Colors.redAccent),
                    SizedBox(width: 10),
                    Text('Switch Account / Sign Out', style: TextStyle(color: Colors.redAccent)),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Color(user.colorValue),
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Crystal-Clear Balance Header: "You Get" vs "You Pay"
          _buildClearBalanceHeader(context, appState),

          // Tab content
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                _buildGroupsTab(context, appState),
                _buildFriendsTab(context, appState),
                const ActivityScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        indicatorColor: const Color(0xFF10B981).withValues(alpha: 0.18),
        backgroundColor: Colors.white,
        elevation: 2,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.group_outlined),
            selectedIcon: Icon(Icons.group, color: Color(0xFF10B981)),
            label: 'Groups',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_alt_outlined),
            selectedIcon: Icon(Icons.people_alt, color: Color(0xFF10B981)),
            label: 'Friends',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: Color(0xFF10B981)),
            label: 'Activity',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF10B981),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
        label: const Text(
          'Split a Bill',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
        ),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          );
        },
      ),
    );
  }

  /// Child-simple balance presentation:
  /// Avoids confusing "owe/owed" words.
  /// Clearly uses "You Get" (Money coming to you) and "You Pay" (Money you need to pay).
  Widget _buildClearBalanceHeader(BuildContext context, AppState appState) {
    final net = appState.totalNetBalance;
    final youGet = appState.totalYouGet;
    final youPay = appState.totalYouPay;

    final isPositive = net > 0.009;
    final isNegative = net < -0.009;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Net status header
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive
                      ? const Color(0xFF10B981).withValues(alpha: 0.12)
                      : isNegative
                          ? const Color(0xFFF43F5E).withValues(alpha: 0.12)
                          : const Color(0xFF64748B).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPositive
                          ? Icons.arrow_downward_rounded
                          : isNegative
                              ? Icons.arrow_upward_rounded
                              : Icons.check_circle_outline_rounded,
                      size: 15,
                      color: isPositive
                          ? const Color(0xFF059669)
                          : isNegative
                              ? const Color(0xFFE11D48)
                              : const Color(0xFF475569),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isPositive
                          ? 'Money coming to you'
                          : isNegative
                              ? 'Money you need to pay'
                              : 'All settled up!',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isPositive
                            ? const Color(0xFF059669)
                            : isNegative
                                ? const Color(0xFFE11D48)
                                : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Total Net Amount
          Text(
            CurrencyFormatter.format(net),
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              color: isPositive
                  ? const Color(0xFF059669)
                  : isNegative
                      ? const Color(0xFFE11D48)
                      : const Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),

          // Two intuitive child-friendly cards: "You Pay" vs "You Get"
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF43F5E).withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_upward_rounded, size: 14, color: Color(0xFFE11D48)),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'You Pay',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF9F1239)),
                          ),
                          Text(
                            CurrencyFormatter.format(youPay),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFE11D48)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_downward_rounded, size: 14, color: Color(0xFF059669)),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'You Get',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF065F46)),
                          ),
                          Text(
                            CurrencyFormatter.format(youGet),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGroupsTab(BuildContext context, AppState appState) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 80),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your Shared Groups',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.12),
                  foregroundColor: const Color(0xFF059669),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Group', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const CreateGroupDialog(),
                ),
              ),
            ],
          ),
        ),
        if (appState.groups.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(child: Text('No groups yet. Tap "+ New Group" to create one!')),
          )
        else
          ...appState.groups.map((group) {
            final balances = appState.getGroupBalances(group.id);
            final userNet = balances[appState.currentUser.id] ?? 0.0;
            final expenses = appState.getGroupExpenses(group.id);

            String statusLabel;
            Color statusBg;
            Color statusColor;

            if (userNet > 0.01) {
              statusLabel = 'You get ${CurrencyFormatter.format(userNet)}';
              statusBg = const Color(0xFFECFDF5);
              statusColor = const Color(0xFF059669);
            } else if (userNet < -0.01) {
              statusLabel = 'You pay ${CurrencyFormatter.format(userNet)}';
              statusBg = const Color(0xFFFFF1F2);
              statusColor = const Color(0xFFE11D48);
            } else {
              statusLabel = 'Settled up';
              statusBg = const Color(0xFFF1F5F9);
              statusColor = const Color(0xFF64748B);
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(_getCategoryEmoji(group.category), style: const TextStyle(fontSize: 22)),
                  ),
                ),
                title: Text(
                  group.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                ),
                subtitle: Text(
                  '${group.memberIds.length} members • ${expenses.length} bills',
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: statusColor,
                    ),
                  ),
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GroupDetailScreen(groupId: group.id),
                    ),
                  );
                },
              ),
            ),
          );
          }),
      ],
    );
  }

  Widget _buildFriendsTab(BuildContext context, AppState appState) {
    final friends = appState.members.where((m) => !m.isCurrentUser).toList();
    final simplifiedDebts = appState.getOverallSimplifiedDebts();

    return ListView(
      padding: const EdgeInsets.only(bottom: 80),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Friends',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.12),
                  foregroundColor: const Color(0xFF059669),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Add Friend', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                onPressed: () => _openAddFriendDialog(context, appState),
              ),
            ],
          ),
        ),
        ...friends.map((friend) {
          final owesYou = simplifiedDebts
              .where((d) => d.fromMemberId == friend.id && d.toMemberId == appState.currentUser.id)
              .fold(0.0, (sum, d) => sum + d.amount);

          final youOwe = simplifiedDebts
              .where((d) => d.fromMemberId == appState.currentUser.id && d.toMemberId == friend.id)
              .fold(0.0, (sum, d) => sum + d.amount);

          String statusLabel;
          Color statusBg;
          Color statusColor;
          double activeDebt = 0.0;
          bool isOwedToYou = false;

          if (owesYou > 0.01) {
            statusLabel = 'Pays you ${CurrencyFormatter.format(owesYou)}';
            statusBg = const Color(0xFFECFDF5);
            statusColor = const Color(0xFF059669);
            activeDebt = owesYou;
            isOwedToYou = true;
          } else if (youOwe > 0.01) {
            statusLabel = 'You pay ${CurrencyFormatter.format(youOwe)}';
            statusBg = const Color(0xFFFFF1F2);
            statusColor = const Color(0xFFE11D48);
            activeDebt = youOwe;
            isOwedToYou = false;
          } else {
            statusLabel = 'Settled up';
            statusBg = const Color(0xFFF1F5F9);
            statusColor = const Color(0xFF64748B);
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: CircleAvatar(
                radius: 20,
                backgroundColor: Color(friend.colorValue),
                child: Text(
                  friend.name.isNotEmpty ? friend.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              title: Text(
                friend.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
              ),
              subtitle: Text(
                friend.email.isNotEmpty ? friend.email : 'No email added',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: statusColor,
                      ),
                    ),
                  ),
                  if (activeDebt > 0.01) ...[
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => SettleUpDialog(
                            initialPayerId: isOwedToYou ? friend.id : appState.currentUser.id,
                            initialReceiverId: isOwedToYou ? appState.currentUser.id : friend.id,
                            initialAmount: activeDebt,
                          ),
                        );
                      },
                      child: const Text('Pay', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }),
      ],
    );
  }

  void _openAddFriendDialog(BuildContext context, AppState appState) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Friend', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Friend\'s Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              decoration: InputDecoration(
                labelText: 'Email Address (Optional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              await appState.addMember(name: name, email: emailCtrl.text.trim());
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Add Friend'),
          ),
        ],
      ),
    );
  }

  void _confirmResetDemo(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Demo Bills?'),
        content: const Text(
          'This will restore the sample Goa Trip and Apartment 4B expenses and balances.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
            onPressed: () async {
              await appState.resetToDemoData();
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Demo data restored!')),
                );
              }
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  String _getCategoryEmoji(GroupCategory category) {
    switch (category) {
      case GroupCategory.trip:
        return '🏖️';
      case GroupCategory.home:
        return '🏠';
      case GroupCategory.couple:
        return '❤️';
      case GroupCategory.event:
        return '🎉';
      case GroupCategory.other:
        return '📁';
    }
  }
}

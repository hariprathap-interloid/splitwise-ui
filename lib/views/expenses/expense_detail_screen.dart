import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/expense.dart';
import '../../state/app_state.dart';
import '../../utils/currency_formatter.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final String expenseId;

  const ExpenseDetailScreen({super.key, required this.expenseId});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final matches = appState.expenses.where((e) => e.id == expenseId);
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Expense Details')),
        body: const Center(child: Text('Expense not found.')),
      );
    }
    final expense = matches.first;

    final payer = appState.getMember(expense.paidByMemberId);
    final group = expense.groupId != null ? appState.getGroup(expense.groupId!) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: 'Delete Expense',
            onPressed: () => _confirmDelete(context, appState, expense),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top card with category & amount
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFF1CC29F).withValues(alpha: 0.15),
                      child: Icon(_getCategoryIcon(expense.category), color: const Color(0xFF1CC29F), size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expense.title,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.format(expense.amount),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1CC29F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Meta Details
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline, color: Color(0xFF1CC29F)),
                    title: const Text('Paid by'),
                    subtitle: Text(
                      payer != null
                          ? (payer.id == appState.currentUser.id ? 'You (${payer.name})' : payer.name)
                          : 'Unknown',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Divider(height: 1),
                  if (group != null) ...[
                    ListTile(
                      leading: const Icon(Icons.group_outlined, color: Color(0xFF1CC29F)),
                      title: const Text('Group'),
                      subtitle: Text(group.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    const Divider(height: 1),
                  ],
                  ListTile(
                    leading: const Icon(Icons.calendar_today_outlined, color: Color(0xFF1CC29F)),
                    title: const Text('Date'),
                    subtitle: Text(CurrencyFormatter.formatDate(expense.date)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.call_split, color: Color(0xFF1CC29F)),
                    title: const Text('Split Method'),
                    subtitle: Text(expense.splitType.displayName),
                  ),
                  if (expense.note?.isNotEmpty == true) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.notes, color: Color(0xFF1CC29F)),
                      title: const Text('Notes'),
                      subtitle: Text(expense.note!),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Splits breakdown
            const Text(
              'Participants & Shares',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: expense.splits.length,
                separatorBuilder: (ctx, i) => const Divider(height: 1),
                itemBuilder: (context, idx) {
                  final split = expense.splits[idx];
                  final member = appState.getMember(split.memberId);
                  final isPayer = split.memberId == expense.paidByMemberId;

                  String subtitle = '';
                  if (split.percentage != null) {
                    subtitle = '${split.percentage!.toStringAsFixed(1)}%';
                  } else if (split.shares != null) {
                    subtitle = '${split.shares} share${split.shares == 1 ? '' : 's'}';
                  }

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: member != null ? Color(member.colorValue) : Colors.grey,
                      child: Text(
                        member != null && member.name.isNotEmpty ? member.name[0] : '?',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Row(
                      children: [
                        Text(
                          member != null
                              ? (member.id == appState.currentUser.id ? 'You (${member.name})' : member.name)
                              : 'Unknown',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (isPayer) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1CC29F).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('Payer', style: TextStyle(fontSize: 10, color: Color(0xFF1CC29F), fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ],
                    ),
                    subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
                    trailing: Text(
                      CurrencyFormatter.format(split.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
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

  void _confirmDelete(BuildContext context, AppState appState, Expense expense) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense?'),
        content: Text('Are you sure you want to delete "${expense.title}"? This will update group balances.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await appState.deleteExpense(expense.id);
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Expense deleted.')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

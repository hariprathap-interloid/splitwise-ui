import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../utils/currency_formatter.dart';
import '../expenses/expense_detail_screen.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final activities = appState.recentActivity;

    if (activities.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 12),
            const Text('No recent activity.', style: TextStyle(fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 80, top: 8),
      itemCount: activities.length,
      separatorBuilder: (ctx, i) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = activities[index];
        final isSettlement = item.type == ActivityType.settlementRecorded;

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: isSettlement
                ? Colors.teal.withValues(alpha: 0.15)
                : const Color(0xFF1CC29F).withValues(alpha: 0.15),
            child: Icon(
              isSettlement ? Icons.check_circle_outline : Icons.receipt_long,
              color: isSettlement ? Colors.teal : const Color(0xFF1CC29F),
              size: 20,
            ),
          ),
          title: Text(
            item.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${item.subtitle}${item.groupName != null ? ' • ${item.groupName}' : ''}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: 2),
              Text(
                CurrencyFormatter.formatDateTime(item.date),
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ),
          trailing: Text(
            CurrencyFormatter.format(item.amount),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isSettlement ? Colors.teal : const Color(0xFF1CC29F),
            ),
          ),
          onTap: () {
            if (!isSettlement) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ExpenseDetailScreen(expenseId: item.id),
                ),
              );
            }
          },
        );
      },
    );
  }
}

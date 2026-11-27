import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/settlement.dart';
import '../../state/app_state.dart';

class SettleUpDialog extends StatefulWidget {
  final String? initialPayerId;
  final String? initialReceiverId;
  final double? initialAmount;
  final String? initialGroupId;

  const SettleUpDialog({
    super.key,
    this.initialPayerId,
    this.initialReceiverId,
    this.initialAmount,
    this.initialGroupId,
  });

  @override
  State<SettleUpDialog> createState() => _SettleUpDialogState();
}

class _SettleUpDialogState extends State<SettleUpDialog> {
  late String _payerId;
  late String _receiverId;
  late TextEditingController _amountController;
  final _noteController = TextEditingController();
  String? _groupId;

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    _payerId = widget.initialPayerId ?? appState.currentUser.id;

    if (widget.initialReceiverId != null) {
      _receiverId = widget.initialReceiverId!;
    } else {
      final others = appState.members.where((m) => m.id != _payerId).toList();
      _receiverId = others.isNotEmpty ? others.first.id : _payerId;
    }

    _amountController = TextEditingController(
      text: widget.initialAmount != null
          ? widget.initialAmount!.toStringAsFixed(2)
          : '',
    );
    _groupId = widget.initialGroupId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Row(
        children: [
          Icon(Icons.send_rounded, color: Color(0xFF10B981)),
          SizedBox(width: 8),
          Text('Record Payment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Who is paying?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _payerId,
                  isExpanded: true,
                  items: appState.members.map((m) {
                    return DropdownMenuItem(
                      value: m.id,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: Color(m.colorValue),
                            child: Text(m.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11)),
                          ),
                          const SizedBox(width: 8),
                          Text(m.id == appState.currentUser.id ? 'You (${m.name})' : m.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _payerId = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            const Text('Who receives the money?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _receiverId,
                  isExpanded: true,
                  items: appState.members.map((m) {
                    return DropdownMenuItem(
                      value: m.id,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: Color(m.colorValue),
                            child: Text(m.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11)),
                          ),
                          const SizedBox(width: 8),
                          Text(m.id == appState.currentUser.id ? 'You (${m.name})' : m.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _receiverId = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Amount field
            const Text('Amount Paid', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
            const SizedBox(height: 6),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixText: '\$ ',
                prefixStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                hintText: '0.00',
              ),
            ),
            const SizedBox(height: 14),

            // Optional Note
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: 'Payment Note (e.g. Cash, Venmo, UPI)',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () async {
            if (_payerId == _receiverId) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Payer and receiver cannot be the same person.')),
              );
              return;
            }

            final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
            if (amount <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter an amount greater than 0.')),
              );
              return;
            }

            final settlement = Settlement(
              id: 'settle_${const Uuid().v4().substring(0, 8)}',
              groupId: _groupId,
              payerId: _payerId,
              receiverId: _receiverId,
              amount: amount,
              date: DateTime.now(),
              note: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
            );

            await appState.addSettlement(settlement);

            if (context.mounted) {
              Navigator.of(context).pop(settlement);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Payment recorded! Balances updated.'),
                  backgroundColor: Color(0xFF10B981),
                ),
              );
            }
          },
          child: const Text('Confirm Payment', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

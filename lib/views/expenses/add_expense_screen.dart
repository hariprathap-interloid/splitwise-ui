import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/expense.dart';
import '../../models/member.dart';
import '../../state/app_state.dart';
import '../../utils/split_calculator.dart';
import '../../utils/currency_formatter.dart';

class AddExpenseScreen extends StatefulWidget {
  final String? preselectedGroupId;

  const AddExpenseScreen({super.key, this.preselectedGroupId});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedGroupId;
  late String _paidByMemberId;
  SplitType _splitType = SplitType.equal;
  String _category = 'Food';
  DateTime _date = DateTime.now();

  final Set<String> _equalSelectedMemberIds = {};
  final Map<String, TextEditingController> _exactControllers = {};
  final Map<String, TextEditingController> _percentageControllers = {};
  final Map<String, int> _sharesMap = {};

  final List<Map<String, String>> _categories = [
    {'name': 'Food', 'emoji': '🍕'},
    {'name': 'Transport', 'emoji': '🚗'},
    {'name': 'Lodging', 'emoji': '🏨'},
    {'name': 'Entertainment', 'emoji': '🎟️'},
    {'name': 'Utilities', 'emoji': '⚡'},
    {'name': 'Groceries', 'emoji': '🛒'},
    {'name': 'General', 'emoji': '🧾'},
  ];

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    _selectedGroupId = widget.preselectedGroupId;
    _paidByMemberId = appState.currentUser.id;

    _initMemberSelections(appState);
  }

  void _initMemberSelections(AppState appState) {
    final participants = _getActiveParticipants(appState);
    _equalSelectedMemberIds.clear();
    _exactControllers.clear();
    _percentageControllers.clear();
    _sharesMap.clear();

    for (final member in participants) {
      _equalSelectedMemberIds.add(member.id);
      _exactControllers[member.id] = TextEditingController();
      _percentageControllers[member.id] = TextEditingController();
      _sharesMap[member.id] = 1;
    }
  }

  List<Member> _getActiveParticipants(AppState appState) {
    if (_selectedGroupId != null) {
      final group = appState.getGroup(_selectedGroupId!);
      if (group != null) {
        return group.memberIds
            .map((id) => appState.getMember(id))
            .whereType<Member>()
            .toList();
      }
    }
    return appState.members;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    for (final c in _exactControllers.values) {
      c.dispose();
    }
    for (final c in _percentageControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  double get _parsedTotalAmount {
    return double.tryParse(_amountController.text.trim()) ?? 0.0;
  }

  void _quickAdd(double amount) {
    final current = _parsedTotalAmount;
    final updated = current + amount;
    _amountController.text = updated.toStringAsFixed(2);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final participants = _getActiveParticipants(appState);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Split a Bill', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _saveExpense(appState, participants),
              child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Group selector pill
            if (appState.groups.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    value: _selectedGroupId,
                    isExpanded: true,
                    hint: const Text('Select a group'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('👥 Direct Friends (No Group)'),
                      ),
                      ...appState.groups.map((g) {
                        return DropdownMenuItem<String?>(
                          value: g.id,
                          child: Text('📁 ${g.name}'),
                        );
                      }),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _selectedGroupId = val;
                        _initMemberSelections(appState);
                        final parts = _getActiveParticipants(appState);
                        if (!parts.any((p) => p.id == _paidByMemberId)) {
                          _paidByMemberId = parts.first.id;
                        }
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Amount Input Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: 'What was this bill for?',
                      hintText: 'e.g. Pizza dinner, Taxi, Movie tickets',
                      prefixIcon: const Icon(Icons.receipt_outlined, color: Color(0xFF64748B)),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    ),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('\$', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF10B981))),
                      const SizedBox(width: 6),
                      IntrinsicWidth(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                          decoration: const InputDecoration(
                            hintText: '0.00',
                            border: InputBorder.none,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Quick tap preset chips
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildPresetChip(10),
                      const SizedBox(width: 8),
                      _buildPresetChip(20),
                      const SizedBox(width: 8),
                      _buildPresetChip(50),
                      const SizedBox(width: 8),
                      _buildPresetChip(100),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Category Horizontal Picker
            const Text('Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  final isSelected = _category == cat['name'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text('${cat['emoji']} ${cat['name']}'),
                      selected: isSelected,
                      selectedColor: const Color(0xFF10B981).withValues(alpha: 0.18),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onSelected: (_) => setState(() => _category = cat['name']!),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Who Paid Pill Selector
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Text('Paid by:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _paidByMemberId,
                        isExpanded: true,
                        items: participants.map((p) {
                          return DropdownMenuItem(
                            value: p.id,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Color(p.colorValue),
                                  child: Text(p.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11)),
                                ),
                                const SizedBox(width: 8),
                                Text(p.id == appState.currentUser.id ? 'You (${p.name})' : p.name),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _paidByMemberId = val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Split Mode Tabs
            const Text('How to Split?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSplitTypeTab(SplitType.equal, '🍕 Equally'),
                  const SizedBox(width: 8),
                  _buildSplitTypeTab(SplitType.exact, '✍️ Custom Exact'),
                  const SizedBox(width: 8),
                  _buildSplitTypeTab(SplitType.percentage, '📊 Percentage'),
                  const SizedBox(width: 8),
                  _buildSplitTypeTab(SplitType.shares, '⚖️ Shares'),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Split Details Container
            _buildSplitDetails(participants),
            const SizedBox(height: 16),

            // Optional Note & Date
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'Notes (Optional)',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.sticky_note_2_outlined, color: Color(0xFF64748B)),
                    ),
                  ),
                  const Divider(color: Color(0xFFF1F5F9)),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.calendar_today_rounded, color: Color(0xFF10B981), size: 20),
                    title: Text('Date: ${CurrencyFormatter.formatDate(_date)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFF94A3B8)),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => _saveExpense(appState, participants),
                child: const Text('Save and Split Bill', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChip(double amount) {
    return InkWell(
      onTap: () => _quickAdd(amount),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '+\$${amount.toInt()}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF334155)),
        ),
      ),
    );
  }

  Widget _buildSplitTypeTab(SplitType type, String label) {
    final isSelected = _splitType == type;
    return InkWell(
      onTap: () => setState(() => _splitType = type),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF10B981) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildSplitDetails(List<Member> participants) {
    switch (_splitType) {
      case SplitType.equal:
        final selectedCount = _equalSelectedMemberIds.length;
        final perPerson = selectedCount > 0 ? _parsedTotalAmount / selectedCount : 0.0;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Who is splitting this?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(
                    selectedCount > 0 ? '\$${perPerson.toStringAsFixed(2)} each' : 'Select at least 1 person',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: selectedCount > 0 ? const Color(0xFF059669) : Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...participants.map((p) {
                final checked = _equalSelectedMemberIds.contains(p.id);
                return CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  activeColor: const Color(0xFF10B981),
                  value: checked,
                  title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: checked ? Text('\$${perPerson.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.bold)) : null,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _equalSelectedMemberIds.add(p.id);
                      } else {
                        if (_equalSelectedMemberIds.length > 1) {
                          _equalSelectedMemberIds.remove(p.id);
                        }
                      }
                    });
                  },
                );
              }),
            ],
          ),
        );

      case SplitType.exact:
        double sum = 0.0;
        for (final p in participants) {
          final amt = double.tryParse(_exactControllers[p.id]?.text.trim() ?? '') ?? 0.0;
          sum += amt;
        }
        final diff = _parsedTotalAmount - sum;
        final isExact = diff.abs() < 0.01 && _parsedTotalAmount > 0;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Specify custom amounts:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(
                    isExact
                        ? '✓ Exact match'
                        : diff > 0
                            ? '\$${diff.toStringAsFixed(2)} remaining'
                            : 'Over by \$${(-diff).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isExact ? const Color(0xFF059669) : Colors.deepOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...participants.map((p) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                      SizedBox(
                        width: 110,
                        child: TextField(
                          controller: _exactControllers[p.id],
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            prefixText: '\$ ',
                            isDense: true,
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );

      case SplitType.percentage:
        double totalPct = 0.0;
        for (final p in participants) {
          final pct = double.tryParse(_percentageControllers[p.id]?.text.trim() ?? '') ?? 0.0;
          totalPct += pct;
        }
        final is100 = (totalPct - 100.0).abs() < 0.05;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Specify percentages:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(
                    '${totalPct.toStringAsFixed(1)}% / 100%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: is100 ? const Color(0xFF059669) : Colors.deepOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...participants.map((p) {
                final pct = double.tryParse(_percentageControllers[p.id]?.text.trim() ?? '') ?? 0.0;
                final calculatedAmt = (_parsedTotalAmount * pct) / 100.0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            if (calculatedAmt > 0)
                              Text('(\$${calculatedAmt.toStringAsFixed(2)})', style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 90,
                        child: TextField(
                          controller: _percentageControllers[p.id],
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            suffixText: '%',
                            isDense: true,
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );

      case SplitType.shares:
        int totalShares = 0;
        for (final p in participants) {
          totalShares += _sharesMap[p.id] ?? 0;
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total Shares: $totalShares', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 10),
              ...participants.map((p) {
                final shares = _sharesMap[p.id] ?? 1;
                final shareAmt = totalShares > 0 ? (_parsedTotalAmount * shares) / totalShares : 0.0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text('(\$${shareAmt.toStringAsFixed(2)})', style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF64748B)),
                        onPressed: shares > 0
                            ? () => setState(() => _sharesMap[p.id] = shares - 1)
                            : null,
                      ),
                      Text('$shares', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Color(0xFF10B981)),
                        onPressed: () => setState(() => _sharesMap[p.id] = shares + 1),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
    }
  }

  void _saveExpense(AppState appState, List<Member> participants) async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter what this bill was for.')),
      );
      return;
    }

    final totalAmount = _parsedTotalAmount;
    if (totalAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an amount greater than \$0.')),
      );
      return;
    }

    SplitCalculationResult splitResult;

    switch (_splitType) {
      case SplitType.equal:
        splitResult = SplitCalculator.calculateEqualSplit(
          totalAmount: totalAmount,
          memberIds: _equalSelectedMemberIds.toList(),
        );
        break;

      case SplitType.exact:
        final map = <String, double>{};
        for (final p in participants) {
          final amt = double.tryParse(_exactControllers[p.id]?.text.trim() ?? '') ?? 0.0;
          if (amt > 0) map[p.id] = amt;
        }
        splitResult = SplitCalculator.calculateExactSplit(
          totalAmount: totalAmount,
          amounts: map,
        );
        break;

      case SplitType.percentage:
        final map = <String, double>{};
        for (final p in participants) {
          final pct = double.tryParse(_percentageControllers[p.id]?.text.trim() ?? '') ?? 0.0;
          if (pct > 0) map[p.id] = pct;
        }
        splitResult = SplitCalculator.calculatePercentageSplit(
          totalAmount: totalAmount,
          percentages: map,
        );
        break;

      case SplitType.shares:
        final map = <String, int>{};
        for (final p in participants) {
          final s = _sharesMap[p.id] ?? 0;
          if (s > 0) map[p.id] = s;
        }
        splitResult = SplitCalculator.calculateSharesSplit(
          totalAmount: totalAmount,
          shares: map,
        );
        break;
    }

    if (!splitResult.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(splitResult.errorMessage ?? 'Please check the split numbers.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final expense = Expense(
      id: 'exp_${const Uuid().v4().substring(0, 8)}',
      groupId: _selectedGroupId,
      title: title,
      amount: totalAmount,
      paidByMemberId: _paidByMemberId,
      splitType: _splitType,
      splits: splitResult.splits,
      category: _category,
      date: _date,
      note: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
    );

    await appState.addExpense(expense);

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bill added and split successfully!'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    }
  }
}

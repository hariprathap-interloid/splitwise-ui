import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group.dart';
import '../../state/app_state.dart';

class CreateGroupDialog extends StatefulWidget {
  const CreateGroupDialog({super.key});

  @override
  State<CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<CreateGroupDialog> {
  final _nameController = TextEditingController();
  GroupCategory _category = GroupCategory.trip;
  final Set<String> _selectedMemberIds = {};

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final friends = appState.members.where((m) => !m.isCurrentUser).toList();

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.group_add, color: Color(0xFF1CC29F)),
          SizedBox(width: 8),
          Text('Create New Group'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Group Name',
                hintText: 'e.g. Summer Vacation, Flat 204',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label_outline),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            const Text(
              'Category',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: GroupCategory.values.map((cat) {
                final isSelected = _category == cat;
                return ChoiceChip(
                  label: Text(cat.displayName),
                  selected: isSelected,
                  selectedColor: const Color(0xFF1CC29F).withValues(alpha: 0.2),
                  onSelected: (_) {
                    setState(() => _category = cat);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Add Members',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              'You (Alex) are included by default.',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            const SizedBox(height: 8),
            ...friends.map((friend) {
              final isChecked = _selectedMemberIds.contains(friend.id);
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                value: isChecked,
                title: Text(friend.name),
                secondary: CircleAvatar(
                  radius: 14,
                  backgroundColor: Color(friend.colorValue),
                  child: Text(
                    friend.name.isNotEmpty ? friend.name[0] : '?',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _selectedMemberIds.add(friend.id);
                    } else {
                      _selectedMemberIds.remove(friend.id);
                    }
                  });
                },
              );
            }),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF1CC29F),
          ),
          onPressed: () async {
            final name = _nameController.text.trim();
            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter a group name.')),
              );
              return;
            }

            final group = await appState.createGroup(
              name: name,
              category: _category,
              memberIds: _selectedMemberIds.toList(),
            );

            if (context.mounted) {
              Navigator.of(context).pop(group);
            }
          },
          child: const Text('Create Group'),
        ),
      ],
    );
  }
}

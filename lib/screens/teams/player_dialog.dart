import 'package:material_ui/material_ui.dart';

const roles = ['Batter', 'Bowler', 'All-rounder', 'Wicketkeeper'];

/// Asks for a name (and a role). Returns null if cancelled or name is empty.
Future<({String name, String role})?> showPlayerDialog(
  BuildContext context, {
  required String title,
  String name = '',
  String role = 'Batter',
  bool withRole = true,
}) {
  return showDialog(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (_, setState) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Name'),
              onChanged: (v) => name = v,
            ),
            if (withRole)
              DropdownButton<String>(
                value: role,
                isExpanded: true,
                items: [
                  for (final r in roles)
                    DropdownMenuItem(value: r, child: Text(r)),
                ],
                onChanged: (v) => setState(() => role = v!),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (name.trim().isEmpty) return;
              Navigator.pop(dialog, (name: name.trim(), role: role));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}

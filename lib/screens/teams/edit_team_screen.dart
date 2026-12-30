import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../providers/team_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/team_logo.dart';
import 'player_dialog.dart';

class EditTeamScreen extends StatelessWidget {
  const EditTeamScreen({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeamProvider>();
    final team = provider.byId(teamId);
    if (team == null) return const Scaffold();

    Future<void> pickLogo() async {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 256,
        maxHeight: 256,
      );
      if (file == null) return;
      provider.setLogo(team, base64Encode(await file.readAsBytes()));
    }

    Future<void> deleteTeam() async {
      final yes = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text('Delete ${team.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (yes != true || !context.mounted) return;
      context.pop();
      provider.deleteTeam(team);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Team')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: TeamLogo(team: team, size: 90)),
          TextButton(
            onPressed: pickLogo,
            child: const Text('Upload team logo'),
          ),
          TextFormField(
            initialValue: team.name,
            decoration: const InputDecoration(labelText: 'Team name'),
            onChanged: (v) {
              if (v.trim().isNotEmpty) provider.renameTeam(team, v.trim());
            },
          ),
          const SizedBox(height: 12),
          const Text('Tap a player to edit. Tap the star to set the captain.'),
          const SizedBox(height: 8),
          for (final p in team.players)
            AppCard(
              onTap: () async {
                final r = await showPlayerDialog(
                  context,
                  title: 'Edit player',
                  name: p.name,
                  role: p.role,
                );
                if (r != null) provider.updatePlayer(team, p, r.name, r.role);
              },
              child: Row(
                children: [
                  Expanded(child: Text('${p.name}\n${p.role}')),
                  IconButton(
                    tooltip: 'Make captain',
                    icon: Icon(
                      team.captainId == p.id ? Icons.star : Icons.star_border,
                    ),
                    onPressed: () => provider.setCaptain(team, p),
                  ),
                  IconButton(
                    tooltip: 'Delete player',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => provider.deletePlayer(team, p),
                  ),
                ],
              ),
            ),
          AppButton(
            text: 'Add player',
            onPressed: () async {
              final r = await showPlayerDialog(context, title: 'New player');
              if (r != null) provider.addPlayer(team, r.name, r.role);
            },
          ),
          const SizedBox(height: 8),
          AppButton(
            text: 'Delete team',
            color: AppColors.red,
            onPressed: deleteTeam,
          ),
        ],
      ),
    );
  }
}

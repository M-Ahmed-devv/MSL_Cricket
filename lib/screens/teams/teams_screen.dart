import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/team_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/team_logo.dart';
import 'player_dialog.dart';

class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeamProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Teams')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (provider.teams.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No teams yet. Add your first team.'),
            ),
          for (final team in provider.teams)
            AppCard(
              onTap: () => context.push('/teams/${team.id}/squad'),
              child: Row(
                children: [
                  TeamLogo(team: team),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('${team.name}\n${team.players.length} players'),
                  ),
                  TextButton(
                    onPressed: () => context.push('/teams/${team.id}'),
                    child: const Text('Edit'),
                  ),
                ],
              ),
            ),
          AppButton(
            text: 'Add team',
            onPressed: () async {
              final result = await showPlayerDialog(
                context,
                title: 'New team',
                withRole: false,
              );
              if (result == null) return;
              final team = provider.addTeam(result.name);
              if (context.mounted) context.push('/teams/${team.id}');
            },
          ),
        ],
      ),
    );
  }
}

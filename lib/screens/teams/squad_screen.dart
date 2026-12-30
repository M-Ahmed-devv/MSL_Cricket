import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/team_provider.dart';
import '../../widgets/app_card.dart';

class SquadScreen extends StatelessWidget {
  const SquadScreen({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context) {
    final team = context.watch<TeamProvider>().byId(teamId);
    if (team == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: Text('${team.name} Squad')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (team.players.isEmpty) const Text('No players yet.'),
          for (final p in team.players)
            AppCard(
              child: Text(
                '${p.name}${team.captainId == p.id ? ' (C)' : ''}\n${p.role}',
              ),
            ),
        ],
      ),
    );
  }
}

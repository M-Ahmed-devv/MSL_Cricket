import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/match.dart';
import '../../models/team.dart';
import '../../providers/match_provider.dart';
import '../../providers/team_provider.dart';
import '../match/match_result_screen.dart';

class TournamentMatchesScreen extends StatelessWidget {
  const TournamentMatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teams = context.watch<TeamProvider>().teams;
    final provider = context.watch<MatchProvider>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (teams.length < 2)
          const Text('Add two teams with at least 2 players each.'),
        for (var i = 0; i < teams.length; i++)
          for (var j = i + 1; j < teams.length; j++)
            _fixture(context, provider, teams[i], teams[j]),
      ],
    );
  }

  Widget _fixture(
      BuildContext context, MatchProvider provider, Team a, Team b) {
    MatchData? played;
    for (final m in provider.finished.reversed) {
      final ids = {m.first.id, m.second.id};
      if (ids.contains(a.id) && ids.contains(b.id)) {
        played = m;
        break;
      }
    }
    return ListTile(
      title: Text('${a.name} vs ${b.name}'),
      subtitle: Text(played?.result ?? 'Tap to start'),
      onTap: () {
        final m = played;
        if (m != null) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => MatchResultScreen(match: m)));
        } else {
          provider.choose(a.id, b.id);
          context.go('/live');
        }
      },
    );
  }
}

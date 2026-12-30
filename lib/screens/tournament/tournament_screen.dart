import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/match.dart';
import '../../models/team.dart';
import '../../providers/match_provider.dart';
import '../../providers/team_provider.dart';
import '../../services/points_table.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/stats_table.dart';
import '../../widgets/team_logo.dart';
import '../match/match_result_screen.dart';

class TournamentScreen extends StatelessWidget {
  const TournamentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teams = context.watch<TeamProvider>().teams;
    final provider = context.watch<MatchProvider>();
    final ready = teams.where((t) => t.players.length >= 2).toList();

    MatchData? played(Team a, Team b) {
      for (final m in provider.finished.reversed) {
        final ids = {m.first.id, m.second.id};
        if (ids.contains(a.id) && ids.contains(b.id)) return m;
      }
      return null;
    }

    Widget fixture(Team a, Team b) {
      final m = played(a, b);
      return AppCard(
        onTap: () {
          if (m != null) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MatchResultScreen(match: m)),
            );
          } else if (provider.live != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Finish or cancel the current match first.'),
              ),
            );
          } else {
            provider.choose(a.id, b.id);
            context.go('/live');
          }
        },
        child: Text('${a.name} vs ${b.name}\n${m?.result ?? 'Tap to start'}'),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mahar Super League'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Teams'),
              Tab(text: 'Matches'),
              Tab(text: 'Points Table'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (teams.isEmpty) const Text('Add teams in the Teams tab.'),
                for (final t in teams)
                  AppCard(
                    child: Row(
                      children: [
                        TeamLogo(team: t),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              final captain = t.players
                                  .where((p) => p.id == t.captainId)
                                  .toList();
                              return Text(
                                '${t.name}\n${t.players.length} players\n'
                                'Captain ${captain.isEmpty ? 'Not assigned' : captain.first.name}',
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                if (ready.length >= 2)
                  AppButton(
                    text: 'Start tournament',
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Tournament fixtures'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < ready.length; i++)
                              for (var j = i + 1; j < ready.length; j++)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Match ${i + 1}, 10 overs'),
                                    Text(
                                      '${ready[i].name} vs ${ready[j].name}',
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        provider.choose(
                                          ready[i].id,
                                          ready[j].id,
                                        );
                                        Navigator.pop(dialogContext);
                                        context.go('/live');
                                      },
                                      child: const Text('Start'),
                                    ),
                                  ],
                                ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (ready.length < 2)
                  const Text('Add two teams with at least 2 players each.'),
                for (var i = 0; i < ready.length; i++)
                  for (var j = i + 1; j < ready.length; j++)
                    fixture(ready[i], ready[j]),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppCard(
                  child: StatsTable(
                    rows: [
                      ['Team', 'P', 'W', 'L', 'Pts', 'NRR'],
                      for (final s in standings(teams, provider.finished))
                        [
                          s.name,
                          '${s.played}',
                          '${s.won}',
                          '${s.lost}',
                          '${s.points}',
                          s.nrr.toStringAsFixed(2),
                        ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

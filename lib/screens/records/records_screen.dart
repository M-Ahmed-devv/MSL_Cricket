import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/match.dart';
import '../../providers/match_provider.dart';
import '../../services/player_stats.dart';
import '../../widgets/app_card.dart';
import '../../widgets/stats_table.dart';
import '../match/pdf_report_screen.dart';
import '../match/match_result_screen.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final finished = context.watch<MatchProvider>().finished;
    final players = playerStats(finished)
        .where((p) => p.name.toLowerCase().contains(search.toLowerCase()));

    final teamNames = finished
        .expand((m) => [m.first.name, m.second.name])
        .toSet();

    final playersByTeam = <String, List<PlayerStats>>{};
    for (final p in players) {
      for (final team in p.teams) {
        playersByTeam.putIfAbsent(team, () => <PlayerStats>[]).add(p);
      }
    }

    final matchesByTeam = <String, List<MatchData>>{};
    for (final m in finished) {
      matchesByTeam.putIfAbsent(m.first.name, () => <MatchData>[]).add(m);
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Records'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Players'),
              Tab(text: 'Matches'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Search player'),
                  onChanged: (v) => setState(() => search = v),
                ),
                const SizedBox(height: 12),
                if (players.isEmpty)
                  const Text('No players found.')
                else
                  for (final team in teamNames) ...[
                    Text(
                      team,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    AppCard(
                      child: StatsTable(
                        rows: [
                          [
                            'Player',
                            'M',
                            'Runs',
                            'HS',
                            'SR',
                            'O',
                            'R',
                            'W',
                            'Econ',
                          ],
                          for (final p in playersByTeam[team] ?? <PlayerStats>[])
                            [
                              p.name,
                              '${p.matches.length}',
                              '${p.runs}',
                              '${p.highest}',
                              p.strikeRate,
                              overs(p.bowlingBalls),
                              '${p.bowlingRuns}',
                              '${p.wickets}',
                              p.economy,
                            ],
                        ],
                      ),
                    ),
                  ],
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (finished.isEmpty) const Text('No saved matches yet.'),
                for (final team in teamNames) ...[
                  if (matchesByTeam.containsKey(team)) ...[
                    Text(
                      team,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    for (final m in matchesByTeam[team]!.reversed)
                      AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MatchResultScreen(match: m),
                                  ),
                                ),
                                child: Text(
                                  '${m.first.name} vs ${m.second.name}\n${m.displayResult}',
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PdfReportScreen(match: m),
                                ),
                              ),
                              child: const Text('PDF'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

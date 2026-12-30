import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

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
                AppCard(
                  child: StatsTable(
                    rows: [
                      ['Player', 'Team', 'M', 'Runs', 'HS', 'Wkts', 'SR'],
                      for (final p in players)
                        [
                          p.name,
                          p.teams.join(', '),
                          '${p.matches.length}',
                          '${p.runs}',
                          '${p.highest}',
                          '${p.wickets}',
                          p.strikeRate,
                        ],
                    ],
                  ),
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (finished.isEmpty) const Text('No saved matches yet.'),
                for (final m in finished.reversed)
                  AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MatchResultScreen(match: m),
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
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/match_provider.dart';
import '../../services/player_stats.dart';

class PlayerRecordsScreen extends StatelessWidget {
  const PlayerRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finished = context.watch<MatchProvider>().finished;
    final stats = playerStats(finished);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Player Records'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: 'Players'), Tab(text: 'Matches')],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration:
                      const InputDecoration(labelText: 'Search player'),
                  onChanged: (v) {},
                ),
                const SizedBox(height: 12),
                for (final p in stats)
                  ListTile(
                    title: Text(p.name),
                    subtitle: Text('Runs: ${p.runs}, Wickets: ${p.wickets}'),
                  ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (finished.isEmpty) const Text('No saved matches yet.'),
                for (final m in finished.reversed)
                  ListTile(
                    title: Text('${m.first.name} vs ${m.second.name}'),
                    subtitle: Text(m.result),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

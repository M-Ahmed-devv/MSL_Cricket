import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/match_provider.dart';
import '../match/match_result_screen.dart';

class MatchRecordsScreen extends StatelessWidget {
  const MatchRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finished = context.watch<MatchProvider>().finished;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Match Records'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: 'Matches'), Tab(text: 'Players')],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (finished.isEmpty) const Text('No saved matches yet.'),
                for (final m in finished.reversed)
                  ListTile(
                    title: Text('${m.first.name} vs ${m.second.name}'),
                    subtitle: Text(m.result),
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => MatchResultScreen(match: m))),
                  ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (finished.isEmpty) const Text('No player records yet.'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

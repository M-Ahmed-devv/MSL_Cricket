import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../models/match.dart';
import '../../widgets/app_card.dart';
import '../../widgets/stats_table.dart';

class ScorecardScreen extends StatelessWidget {
  const ScorecardScreen({super.key, required this.match});

  final MatchData match;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Match Scorecard')),
      body: Builder(
        builder: (context) {
          final scale = responsiveScale(context);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (var i = 0; i <= match.current; i++) ...[
                Text(
                  inningsTitle(match, i),
                  style: TextStyle(fontSize: 18 * scale, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text('Batting - ${match.batTeam(i).name}'),
                AppCard(child: StatsTable(rows: battingRows(match, i))),
                AppCard(child: Text('Extras: ${match.innings(i).extras}')),
                if (extrasBreakdown(match.innings(i)).isNotEmpty)
                  AppCard(child: Text(extrasBreakdown(match.innings(i)))),
                Text('Bowling - ${match.bowlTeam(i).name}'),
                AppCard(child: StatsTable(rows: bowlingRows(match, i))),
                if (match.innings(i).fall.isNotEmpty)
                  AppCard(
                    child: Text(
                      'Fall of wickets\n${match.innings(i).fall.join('\n')}',
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/match_provider.dart';
import '../../providers/team_provider.dart';
import '../../services/points_table.dart';
import '../../widgets/app_card.dart';
import '../../widgets/stats_table.dart';

class TournamentPointsTable extends StatelessWidget {
  const TournamentPointsTable({super.key});

  @override
  Widget build(BuildContext context) {
    final teams = context.watch<TeamProvider>().teams;
    final provider = context.watch<MatchProvider>();
    final standing = standings(teams, provider.finished);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: StatsTable(rows: [
            ['Team', 'P', 'W', 'L', 'Pts', 'NRR'],
            for (final s in standing)
              [s.name, '${s.played}', '${s.won}', '${s.lost}', '${s.points}', s.nrr.toStringAsFixed(2)],
          ]),
        ),
      ],
    );
  }
}

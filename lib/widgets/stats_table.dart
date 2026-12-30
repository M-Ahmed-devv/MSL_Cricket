import 'package:material_ui/material_ui.dart';

import '../core/responsive.dart';
import '../models/match.dart';

String inningsTitle(MatchData m, int i) {
  final s = m.innings(i);
  return '${m.batTeam(i).name} vs ${m.bowlTeam(i).name}: ${s.runs}/${s.wickets} (${overs(s.balls)} overs)';
}

/// First row is the header. Also used by the PDF report.
List<List<String>> battingRows(MatchData m, int i) => [
  ['Batter', 'R', 'B', '4s', '6s', 'SR'],
  for (final e in m.innings(i).batting.entries)
    [
      '${m.nameOf(e.key)}\n${e.value.out.isEmpty ? 'not out' : e.value.out}',
      '${e.value.runs}',
      '${e.value.balls}',
      '${e.value.fours}',
      '${e.value.sixes}',
      e.value.balls == 0
          ? '-'
          : (e.value.runs * 100 / e.value.balls).toStringAsFixed(1),
    ],
];

List<List<String>> bowlingRows(MatchData m, int i) => [
  ['Bowler', 'O', 'M', 'R', 'W', 'Econ'],
  for (final e in m.innings(i).bowling.entries)
    [
      m.nameOf(e.key),
      overs(e.value.balls),
      '${e.value.maidens}',
      '${e.value.runs}',
      '${e.value.wickets}',
      e.value.balls == 0
          ? '-'
          : (e.value.runs * 6 / e.value.balls).toStringAsFixed(2),
    ],
];

class StatsTable extends StatelessWidget {
  const StatsTable({super.key, required this.rows});

  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final scale = responsiveScale(context);
    return Table(
      columnWidths: const {0: FlexColumnWidth(3)},
      children: [
        for (var r = 0; r < rows.length; r++)
          TableRow(
            children: [
              for (final cell in rows[r])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    cell,
                    style: TextStyle(
                      fontSize: 12 * scale,
                      fontWeight: r == 0 ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

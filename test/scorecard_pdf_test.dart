import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msl_cricket/models/match.dart';
import 'package:msl_cricket/models/team.dart';
import 'package:msl_cricket/screens/match/scorecard_screen.dart';
import 'package:msl_cricket/services/pdf_service.dart';

MatchData makeMatch() => MatchData(
  first: Team(
    id: 'batting',
    name: 'Batting XI',
    players: [
      Player(id: 'batter', name: 'Batter'),
      Player(id: 'other', name: 'Other'),
    ],
  ),
  second: Team(
    id: 'bowling',
    name: 'Bowling XI',
    players: [Player(id: 'bowler', name: 'Bowler')],
  ),
  totalOvers: 10,
  events: [
    [
      {'k': 'bat', 'id': 'batter'},
      {'k': 'bat', 'id': 'other'},
      {'k': 'bowl', 'id': 'bowler'},
      {'k': 'ball', 'r': 1, 'x': 'b', 'how': ''},
      {'k': 'ball', 'r': 2, 'x': 'wd', 'how': ''},
      {'k': 'ball', 'r': 1, 'x': 'nb', 'how': ''},
      {'k': 'ball', 'r': 2, 'x': 'lb', 'how': ''},
    ],
    [],
  ],
);

void main() {
  testWidgets('Scorecard displays the extras breakdown', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ScorecardScreen(match: makeMatch())),
    );

    expect(find.textContaining('b 1, lb 2, wd 3, nb 1'), findsOneWidget);
  });

  test('match PDF builds with bundled fonts offline', () async {
    final pdf = await buildMatchPdf(makeMatch());

    expect(String.fromCharCodes(pdf.take(4)), '%PDF');
  });
}

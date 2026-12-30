import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:msl_cricket/models/match.dart';
import 'package:msl_cricket/models/team.dart';
import 'package:msl_cricket/providers/match_provider.dart';
import 'package:msl_cricket/screens/match/live_scoring_screen.dart';

void main() {
  testWidgets('Live scoring shows batting, bowling and current-over stats', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final match = MatchData(
      first: Team(
        id: 'batting',
        name: 'Batting XI',
        players: [
          Player(id: 'striker', name: 'Striker'),
          Player(id: 'non-striker', name: 'Non-striker'),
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
          {'k': 'bat', 'id': 'striker'},
          {'k': 'bat', 'id': 'non-striker'},
          {'k': 'bowl', 'id': 'bowler'},
          {'k': 'ball', 'r': 4, 'x': '', 'how': ''},
        ],
        [],
      ],
    );
    final matches = MatchProvider()..live = match;

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: matches,
        child: const MaterialApp(home: LiveScoringScreen()),
      ),
    );

    expect(find.text('Batting'), findsOneWidget);
    expect(find.text('Bowling'), findsOneWidget);
    expect(find.textContaining('This over: 4'), findsOneWidget);
    expect(find.text('Econ'), findsOneWidget);

    await tester.tap(find.text('5+'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '4');
    await tester.tap(find.text('Add runs'));
    await tester.pumpAndSettle();
    expect(find.text('Enter at least 5 runs'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '7');
    await tester.tap(find.text('Add runs'));
    await tester.pumpAndSettle();
    expect(match.events[0].last['r'], 7);
  });
}

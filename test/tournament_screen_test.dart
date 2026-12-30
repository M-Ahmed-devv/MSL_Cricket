import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:msl_cricket/models/team.dart';
import 'package:msl_cricket/providers/match_provider.dart';
import 'package:msl_cricket/providers/team_provider.dart';
import 'package:msl_cricket/screens/tournament/tournament_screen.dart';

void main() {
  testWidgets('Start tournament opens the numbered match fixtures', (
    WidgetTester tester,
  ) async {
    final teams = TeamProvider()
      ..teams.addAll([
        Team(
          id: 'one',
          name: 'Team One',
          captainId: 'one-captain',
          players: [
            Player(id: 'one-captain', name: 'Captain One'),
            Player(id: 'one-player', name: 'Player One'),
          ],
        ),
        Team(
          id: 'two',
          name: 'Team Two',
          captainId: 'two-captain',
          players: [
            Player(id: 'two-captain', name: 'Captain Two'),
            Player(id: 'two-player', name: 'Player Two'),
          ],
        ),
      ]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: teams),
          ChangeNotifierProvider.value(value: MatchProvider()),
        ],
        child: const MaterialApp(home: TournamentScreen()),
      ),
    );

    expect(find.textContaining('Captain Captain One'), findsOneWidget);
    await tester.tap(find.text('Start tournament'));
    await tester.pumpAndSettle();

    expect(find.text('Match 1, 10 overs'), findsOneWidget);
    expect(find.textContaining('Team One vs Team Two'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });
}

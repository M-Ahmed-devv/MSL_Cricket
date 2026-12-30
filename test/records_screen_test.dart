import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:msl_cricket/models/match.dart';
import 'package:msl_cricket/models/team.dart';
import 'package:msl_cricket/providers/match_provider.dart';
import 'package:msl_cricket/screens/records/records_screen.dart';

void main() {
  testWidgets('Saved match records provide a direct PDF action', (
    WidgetTester tester,
  ) async {
    final match = MatchData(
      first: Team(
        id: 'one',
        name: 'Team One',
        players: [Player(id: 'one-player', name: 'Player One')],
      ),
      second: Team(
        id: 'two',
        name: 'Team Two',
        players: [Player(id: 'two-player', name: 'Player Two')],
      ),
      totalOvers: 10,
    );
    final matches = MatchProvider()..finished.add(match);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: matches,
        child: const MaterialApp(home: RecordsScreen()),
      ),
    );
    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();

    expect(find.text('PDF'), findsOneWidget);
  });
}

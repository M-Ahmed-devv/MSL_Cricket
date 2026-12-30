import 'package:flutter_test/flutter_test.dart';
import 'package:msl_cricket/models/match.dart';
import 'package:msl_cricket/models/team.dart';
import 'package:msl_cricket/widgets/stats_table.dart';

Team makeTeam(String id, String name, List<String> playerIds) => Team(
  id: id,
  name: name,
  players: [
    for (final playerId in playerIds)
      Player(id: playerId, name: playerId.toUpperCase()),
  ],
);

void main() {
  final first = makeTeam('first', 'First', ['p1', 'p2']);
  final second = makeTeam('second', 'Second', ['p3', 'p4']);

  test('automatic Player of the Match is saved with the match', () {
    final match = MatchData(
      first: first,
      second: second,
      totalOvers: 10,
      events: [
        [
          {'k': 'bat', 'id': 'p1'},
          {'k': 'bat', 'id': 'p2'},
          {'k': 'bowl', 'id': 'p3'},
          for (var i = 0; i < 5; i++) {'k': 'ball', 'r': 6, 'x': '', 'how': ''},
        ],
        [
          {'k': 'bat', 'id': 'p3'},
          {'k': 'bat', 'id': 'p4'},
          {'k': 'bowl', 'id': 'p1'},
          {'k': 'ball', 'r': 0, 'x': '', 'how': 'Bowled'},
        ],
      ],
    );

    expect(match.automaticPlayerOfMatchId, 'p1');
    expect(match.playerOfMatch, 'P1');
    match.playerOfMatchId = match.automaticPlayerOfMatchId;
    expect(MatchData.fromJson(match.toJson()).playerOfMatchId, 'p1');
  });

  test('a live match does not persist a provisional Player of the Match', () {
    final match = MatchData(
      first: first,
      second: second,
      totalOvers: 10,
      events: [
        [
          {'k': 'bat', 'id': 'p1'},
          {'k': 'bat', 'id': 'p2'},
          {'k': 'bowl', 'id': 'p3'},
          {'k': 'ball', 'r': 1, 'x': '', 'how': ''},
        ],
        [],
      ],
    );
    final restored = MatchData.fromJson(match.toJson());
    restored.events[1].addAll([
      {'k': 'bat', 'id': 'p3'},
      {'k': 'bat', 'id': 'p4'},
      {'k': 'bowl', 'id': 'p2'},
      for (var i = 0; i < 5; i++) {'k': 'ball', 'r': 6, 'x': '', 'how': ''},
    ]);

    expect(restored.playerOfMatchId, isNull);
    expect(restored.automaticPlayerOfMatchId, 'p3');
  });

  test(
    'innings tracks maiden overs and the current over for score displays',
    () {
      final match = MatchData(
        first: first,
        second: second,
        totalOvers: 10,
        events: [
          [
            {'k': 'bat', 'id': 'p1'},
            {'k': 'bat', 'id': 'p2'},
            {'k': 'bowl', 'id': 'p3'},
            for (var i = 0; i < 6; i++)
              {'k': 'ball', 'r': 0, 'x': '', 'how': ''},
            {'k': 'bowl', 'id': 'p4'},
            {'k': 'ball', 'r': 2, 'x': '', 'how': ''},
          ],
          [],
        ],
      );

      final innings = match.innings(0);
      expect(innings.bowling['p3']!.maidens, 1);
      expect(innings.thisOver, ['2']);
      expect(bowlingRows(match, 0).first, [
        'Bowler',
        'O',
        'M',
        'R',
        'W',
        'Econ',
      ]);
    },
  );

  test('innings breaks extras down by type', () {
    final match = MatchData(
      first: first,
      second: second,
      totalOvers: 10,
      events: [
        [
          {'k': 'bat', 'id': 'p1'},
          {'k': 'bat', 'id': 'p2'},
          {'k': 'bowl', 'id': 'p3'},
          {'k': 'ball', 'r': 1, 'x': 'b', 'how': ''},
          {'k': 'ball', 'r': 2, 'x': 'wd', 'how': ''},
          {'k': 'ball', 'r': 1, 'x': 'nb', 'how': ''},
          {'k': 'ball', 'r': 2, 'x': 'lb', 'how': ''},
        ],
        [],
      ],
    );

    final innings = match.innings(0);
    expect(innings.extras, 7);
    expect(innings.extrasByType, {'b': 1, 'wd': 3, 'nb': 1, 'lb': 2});
    expect(extrasBreakdown(innings), 'b 1, lb 2, wd 3, nb 1');
  });
}

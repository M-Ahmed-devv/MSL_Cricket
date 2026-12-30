import '../models/match.dart';

class PlayerStats {
  PlayerStats(this.name);
  String name;
  final Set<MatchData> matches = {};
  final Set<String> teams = {};
  int runs = 0, balls = 0, highest = 0, wickets = 0;
  int bowlingBalls = 0, bowlingRuns = 0;

  String get strikeRate =>
      balls == 0 ? '-' : (runs * 100 / balls).toStringAsFixed(0);

  String get economy => bowlingBalls == 0
      ? '-'
      : (bowlingRuns * 6 / bowlingBalls).toStringAsFixed(2);
}

/// Counts a match for a player only if they batted or bowled in it.
List<PlayerStats> playerStats(List<MatchData> finished) {
  final all = <String, PlayerStats>{};
  for (final m in finished) {
    PlayerStats of(String id) {
      final p = all.putIfAbsent(id, () => PlayerStats(m.nameOf(id)));
      p.name = m.nameOf(id);
      p.matches.add(m);
      final team = m.playerTeamName(id);
      if (team.isNotEmpty) p.teams.add(team);
      return p;
    }

    for (var i = 0; i < 2; i++) {
      final innings = m.innings(i);
      innings.batting.forEach((id, b) {
        final p = of(id);
        p.runs += b.runs;
        p.balls += b.balls;
        if (b.runs > p.highest) p.highest = b.runs;
      });
      innings.bowling.forEach((id, b) {
        final p = of(id);
        p.wickets += b.wickets;
        p.bowlingBalls += b.balls;
        p.bowlingRuns += b.runs;
      });
    }
  }
  return all.values.toList()..sort((a, b) => b.runs.compareTo(a.runs));
}

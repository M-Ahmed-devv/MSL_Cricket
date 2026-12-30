import '../models/match.dart';
import '../models/team.dart';

class Standing {
  Standing(this.name);
  final String name;
  int played = 0, won = 0, lost = 0, points = 0;
  int runsFor = 0, ballsFor = 0, runsAgainst = 0, ballsAgainst = 0;

  double get nrr =>
      (ballsFor == 0 ? 0 : runsFor * 6 / ballsFor) -
      (ballsAgainst == 0 ? 0 : runsAgainst * 6 / ballsAgainst);
}

/// Win 2 points, tie 1, loss 0. An all-out side counts its full overs for NRR.
List<Standing> standings(List<Team> teams, List<MatchData> matches) {
  final table = {for (final t in teams) t.id: Standing(t.name)};
  for (final m in matches) {
    final scores = [m.innings(0), m.innings(1)];
    int balls(int i) => scores[i].wickets >= m.batTeam(i).players.length - 1
        ? m.totalOvers * 6
        : scores[i].balls;
    for (var i = 0; i < 2; i++) {
      final row = table[m.batTeam(i).id];
      if (row == null) continue;
      final me = scores[i].runs, them = scores[1 - i].runs;
      row.played++;
      if (me > them) {
        row.won++;
        row.points += 2;
      } else if (me < them) {
        row.lost++;
      } else {
        row.points++;
      }
      row.runsFor += me;
      row.ballsFor += balls(i);
      row.runsAgainst += them;
      row.ballsAgainst += balls(1 - i);
    }
  }
  return table.values.toList()..sort(
    (a, b) => a.points != b.points
        ? b.points.compareTo(a.points)
        : b.nrr.compareTo(a.nrr),
  );
}

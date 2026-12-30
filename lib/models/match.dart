import 'team.dart';

class Batting {
  int runs = 0, balls = 0, fours = 0, sixes = 0;
  String out = '';
}

class Bowling {
  int balls = 0, runs = 0, wickets = 0;
  int maidens = 0;
}

String overs(int balls) => '${balls ~/ 6}.${balls % 6}';

/// Score of one innings, worked out from its list of events.
class Innings {
  String? striker, nonStriker, bowler, lastBowler;
  int runs = 0, wickets = 0, balls = 0, extras = 0;
  int currentOverRuns = 0;
  final Map<String, int> extrasByType = {};
  final Map<String, Batting> batting = {};
  final Map<String, Bowling> bowling = {};
  final List<String> log = [];
  final List<String> fall = [];
  final List<String> thisOver = [];
}

class MatchData {
  MatchData({
    required this.first,
    required this.second,
    required this.totalOvers,
    this.current = 0,
    List<List<Map<String, dynamic>>>? events,
    this.playerOfMatchId,
    this.superOverOf,
  }) : events = events ?? [[], []];

  final Team first, second; // first = batting first
  final int totalOvers;
  int current; // 0 or 1
  final List<List<Map<String, dynamic>>> events;
  String? playerOfMatchId;

  /// The tied match this super over was played after, if this is a super over.
  final MatchData? superOverOf;

  String? get playerOfMatch {
    final id = playerOfMatchId ?? automaticPlayerOfMatchId;
    return id == null ? null : nameOf(id);
  }

  String? get automaticPlayerOfMatchId {
    final contributions = <String, int>{};
    for (var i = 0; i < 2; i++) {
      final score = innings(i);
      for (final entry in score.batting.entries) {
        contributions.update(
          entry.key,
          (value) => value + entry.value.runs,
          ifAbsent: () => entry.value.runs,
        );
      }
      for (final entry in score.bowling.entries) {
        contributions.update(
          entry.key,
          (value) => value + entry.value.wickets * 20,
          ifAbsent: () => entry.value.wickets * 20,
        );
      }
    }
    if (contributions.isEmpty) return null;
    return contributions.entries
        .reduce(
          (best, candidate) => candidate.value > best.value ? candidate : best,
        )
        .key;
  }

  Team batTeam(int i) => i == 0 ? first : second;
  Team bowlTeam(int i) => i == 0 ? second : first;

  /// Runs scored in each completed over of innings `i` (not the current
  /// incomplete over), following the same over-boundary rules as `innings`.
  List<int> overTotals(int i) {
    final totals = <int>[];
    int overRuns = 0;
    int legalBalls = 0;
    for (final e in events[i]) {
      if (e['k'] != 'ball') continue;
      final x = e['x'];
      final r = e['r'] as int;
      final legal = x != 'wd' && x != 'nb';
      final total = r + (legal ? 0 : 1);
      overRuns += total;
      if (legal) legalBalls++;
      if (legalBalls == 6) {
        totals.add(overRuns);
        overRuns = 0;
        legalBalls = 0;
      }
    }
    return totals;
  }

  /// Ball-by-ball log entries grouped per over, e.g. [[...], [...]].
  /// The current (possibly incomplete) over is included as the last group.
  List<List<String>> overTimelines(int i) {
    final overLines = <List<String>>[];
    final current = <String>[];
    int legalBalls = 0;
    for (final e in events[i]) {
      if (e['k'] != 'ball') continue;
      final x = e['x'];
      final r = e['r'] as int;
      final how = e['how'];
      current.add('${x.isEmpty ? '' : '$x '}$r${how.isEmpty ? '' : ' w'}');
      final legal = x != 'wd' && x != 'nb';
      if (legal) legalBalls++;
      if (legalBalls == 6) {
        overLines.add(List.from(current));
        current.clear();
        legalBalls = 0;
      }
    }
    if (current.isNotEmpty) overLines.add(List.from(current));
    return overLines;
  }

  /// The team name the player belongs to, for showing with a batter/bowler name.
  String playerTeamName(String? id) {
    if (id == null) return '';
    if (first.players.any((p) => p.id == id)) return first.name;
    if (second.players.any((p) => p.id == id)) return second.name;
    return '';
  }

  Innings innings(int i) {
    final s = Innings();
    void swap() {
      final t = s.striker;
      s.striker = s.nonStriker;
      s.nonStriker = t;
    }

    for (final e in events[i]) {
      if (e['k'] == 'bat') {
        s.batting[e['id']] = Batting();
        if (s.striker == null) {
          s.striker = e['id'];
        } else {
          s.nonStriker = e['id'];
        }
        continue;
      }
      if (e['k'] == 'bowl') {
        s.bowler = e['id'];
        s.bowling.putIfAbsent(e['id'], () => Bowling());
        continue;
      }
      final String x = e['x'];
      final int r = e['r'];
      final String how = e['how'];
      final legal = x != 'wd' && x != 'nb';
      final total = r + (legal ? 0 : 1);
      final extraRuns = (legal ? 0 : 1) + (x.isNotEmpty && x != 'nb' ? r : 0);
      final bat = s.batting[s.striker]!;
      final bowl = s.bowling[s.bowler]!;

      s.runs += total;
      s.extras += extraRuns;
      if (x.isNotEmpty) {
        s.extrasByType.update(
          x,
          (value) => value + extraRuns,
          ifAbsent: () => extraRuns,
        );
      }
      if (x != 'wd') {
        bat.balls++;
        if (x == '' || x == 'nb') {
          bat.runs += r;
          if (r == 4) bat.fours++;
          if (r == 6) bat.sixes++;
        }
      }
      if (x != 'b' && x != 'lb') {
        bowl.runs += total;
        s.currentOverRuns += total;
      }
      s.thisOver.add(x.isEmpty ? '$r' : '$x${r == 0 ? '' : ' $r'}');
      if (legal) {
        s.balls++;
        bowl.balls++;
      }
      s.log.add('${x.isEmpty ? '' : '$x '}$r${how.isEmpty ? '' : ' W'}');

      final String? outId = how.isEmpty
          ? null
          : (e['nonStrikerOut'] == true ? s.nonStriker : s.striker);
      if (r.isOdd) swap();
      if (outId != null) {
        s.batting[outId]!.out = how;
        s.wickets++;
        s.fall.add(
          '${s.wickets}-${s.runs}  ${nameOf(outId)} (${overs(s.balls)} ov)',
        );
        if (how != 'Run out') bowl.wickets++;
        if (s.striker == outId) {
          s.striker = null;
        } else {
          s.nonStriker = null;
        }
      }
      if (legal && s.balls % 6 == 0) {
        if (s.currentOverRuns == 0) bowl.maidens++;
        s.currentOverRuns = 0;
        s.thisOver.clear();
        swap();
        s.lastBowler = s.bowler;
        s.bowler = null;
      }
    }
    return s;
  }

  bool get inningsOver {
    final s = innings(current);
    return s.wickets >= batTeam(current).players.length - 1 ||
        s.balls >= totalOvers * 6 ||
        (current == 1 && s.runs > innings(0).runs);
  }

  String get result {
    final a = innings(0), b = innings(1);
    if (a.runs == b.runs) return 'Match tied';
    if (a.runs > b.runs) return '${first.name} won by ${a.runs - b.runs} runs';
    final left = second.players.length - 1 - b.wickets;
    return '${second.name} won by $left wickets';
  }

  /// Result text that includes the original tied match when this is a
  /// super over, so both matches read as one story.
  String get displayResult {
    if (superOverOf == null) return result;
    return '${superOverOf!.result} — Super Over: $result';
  }

  String nameOf(String? id) {
    for (final p in [...first.players, ...second.players]) {
      if (p.id == id) return p.name;
    }
    return '?';
  }

  Map<String, dynamic> toJson() => {
    'first': first.toJson(),
    'second': second.toJson(),
    'overs': totalOvers,
    'current': current,
    'events': events,
    'playerOfMatchId': playerOfMatchId,
    if (superOverOf != null) 'superOverOf': superOverOf!.toJson(),
  };

  factory MatchData.fromJson(Map<String, dynamic> j) => MatchData(
    first: Team.fromJson(j['first']),
    second: Team.fromJson(j['second']),
    totalOvers: j['overs'],
    current: j['current'],
    playerOfMatchId: j['playerOfMatchId'],
    superOverOf: j['superOverOf'] == null
        ? null
        : MatchData.fromJson(Map<String, dynamic>.from(j['superOverOf'])),
    events: [
      for (final list in j['events'])
        [for (final e in list) Map<String, dynamic>.from(e)],
    ],
  );
}

String extrasBreakdown(Innings innings) => [
  for (final type in const ['b', 'lb', 'wd', 'nb'])
    if ((innings.extrasByType[type] ?? 0) > 0)
      '$type ${innings.extrasByType[type]}',
].join(', ');

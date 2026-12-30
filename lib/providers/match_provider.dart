import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/match.dart';
import '../models/team.dart';
import '../services/cloud_service.dart';

class MatchProvider extends ChangeNotifier {
  MatchData? live;
  List<MatchData> finished = [];

  /// Team ids picked from a tournament fixture.
  (String, String)? preset;

  void choose(String a, String b) {
    preset = (a, b);
    notifyListeners();
  }

  final _cloud = CloudService();

  Future<void> load() async {
    live = null;
    finished = [];
    preset = null;
    notifyListeners();
    final current = await _cloud.readAll('live');
    final saved = await _cloud.readAll('matches');
    live = current.isEmpty
        ? null
        : MatchData.fromJson(jsonDecode(current.first));
    finished = [for (final t in saved) MatchData.fromJson(jsonDecode(t))];
    notifyListeners();
  }

  void _changed() {
    notifyListeners();
    if (live == null) {
      _cloud.delete('live', 'match');
    } else {
      _cloud.write('live', 'match', jsonEncode(live!.toJson()));
    }
  }

  void start(Team first, Team second, int totalOvers, {MatchData? superOverOf}) {
    Team copy(Team t) => Team.fromJson(t.toJson()..['logo'] = null);
    live = MatchData(
      first: copy(first),
      second: copy(second),
      totalOvers: totalOvers,
      superOverOf: superOverOf,
    );
    preset = null;
    _changed();
  }

  void add(Map<String, dynamic> event) {
    live!.events[live!.current].add(event);
    _changed();
  }

  void undo() {
    final m = live!;
    if (m.events[m.current].isEmpty && m.current == 1) m.current = 0;
    if (m.events[m.current].isNotEmpty) m.events[m.current].removeLast();
    _changed();
  }

  void secondInnings() {
    live!.current = 1;
    _changed();
  }

  void finish() {
    finished.add(live!);
    _cloud.write(
      'matches',
      DateTime.now().millisecondsSinceEpoch.toString(),
      jsonEncode(live!.toJson()),
    );
    live = null;
    _changed();
  }

  void cancel() {
    live = null;
    _changed();
  }

  void superOver() {
    final m = live!;
    // Super over: one over per side, players picked again from scratch.
    // Embed the tied match inside the new match so both show together.
    start(m.first, m.second, 1, superOverOf: m);
  }
}

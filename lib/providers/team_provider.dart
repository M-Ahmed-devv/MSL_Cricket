import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/team.dart';
import '../services/cloud_service.dart';

class TeamProvider extends ChangeNotifier {
  final _cloud = CloudService();
  List<Team> teams = [];

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> load() async {
    teams = [];
    notifyListeners();
    teams = [
      for (final text in await _cloud.readAll('teams'))
        Team.fromJson(jsonDecode(text)),
    ];
    notifyListeners();
  }

  Team? byId(String id) {
    for (final t in teams) {
      if (t.id == id) return t;
    }
    return null;
  }

  void _changed(Team team) {
    notifyListeners();
    _cloud.write('teams', team.id, jsonEncode(team.toJson()));
  }

  Team addTeam(String name) {
    final team = Team(id: _newId(), name: name);
    teams.add(team);
    _changed(team);
    return team;
  }

  void deleteTeam(Team team) {
    teams.remove(team);
    notifyListeners();
    _cloud.delete('teams', team.id);
  }

  void renameTeam(Team team, String name) {
    team.name = name;
    _changed(team);
  }

  void setLogo(Team team, String logo) {
    team.logo = logo;
    _changed(team);
  }

  void setCaptain(Team team, Player player) {
    team.captainId = player.id;
    _changed(team);
  }

  void addPlayer(Team team, String name, String role) {
    team.players.add(Player(id: _newId(), name: name, role: role));
    _changed(team);
  }

  void updatePlayer(Team team, Player player, String name, String role) {
    player.name = name;
    player.role = role;
    _changed(team);
  }

  void deletePlayer(Team team, Player player) {
    team.players.remove(player);
    if (team.captainId == player.id) team.captainId = null;
    _changed(team);
  }
}

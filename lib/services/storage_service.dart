import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/team.dart';

class StorageService {
  static const _key = 'teams';

  Future<List<Team>> loadTeams() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return [];
    return (jsonDecode(text) as List).map((t) => Team.fromJson(t)).toList();
  }

  Future<void> saveTeams(List<Team> teams) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(teams.map((t) => t.toJson()).toList()),
    );
  }
}

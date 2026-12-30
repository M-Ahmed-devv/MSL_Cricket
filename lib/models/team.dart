class Player {
  Player({required this.id, required this.name, this.role = 'Batter'});

  final String id;
  String name;
  String role;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'role': role};

  factory Player.fromJson(Map<String, dynamic> j) =>
      Player(id: j['id'], name: j['name'], role: j['role']);
}

class Team {
  Team({
    required this.id,
    required this.name,
    this.logo,
    this.captainId,
    List<Player>? players,
  }) : players = players ?? [];

  final String id;
  String name;
  String? logo; // picture saved as base64 text
  String? captainId;
  final List<Player> players;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'logo': logo,
    'captainId': captainId,
    'players': players.map((p) => p.toJson()).toList(),
  };

  factory Team.fromJson(Map<String, dynamic> j) => Team(
    id: j['id'],
    name: j['name'],
    logo: j['logo'],
    captainId: j['captainId'],
    players: (j['players'] as List).map((p) => Player.fromJson(p)).toList(),
  );
}

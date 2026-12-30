import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/team.dart';
import '../../providers/match_provider.dart';
import '../../providers/team_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_dropdown.dart';

class NewMatchScreen extends StatefulWidget {
  const NewMatchScreen({super.key});

  @override
  State<NewMatchScreen> createState() => _NewMatchScreenState();
}

class _NewMatchScreenState extends State<NewMatchScreen> {
  Team? a, b, toss;
  String elected = 'Bat';
  String oversText = '10';

  @override
  void initState() {
    super.initState();
    final preset = context.read<MatchProvider>().preset;
    if (preset == null) return;
    final teams = context.read<TeamProvider>();
    a = teams.byId(preset.$1);
    b = teams.byId(preset.$2);
  }

  @override
  Widget build(BuildContext context) {
    final teams = context
        .watch<TeamProvider>()
        .teams
        .where((t) => t.players.length >= 2)
        .toList();
    if (!teams.contains(a)) a = null;
    if (!teams.contains(b)) b = null;
    if (toss != a && toss != b) toss = null;

    final count = int.tryParse(oversText) ?? 0;
    final ready = a != null &&
        b != null &&
        a != b &&
        toss != null &&
        count >= 1 &&
        count <= 50;

    return Scaffold(
      appBar: AppBar(title: const Text('New Match')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (teams.length < 2)
            const Text('Add two teams with at least 2 players each.'),
          AppDropdown<Team>(
              label: 'Team A',
              value: a,
              items: teams,
              text: (t) => t.name,
              onChanged: (t) => setState(() => a = t)),
          AppDropdown<Team>(
              label: 'Team B',
              value: b,
              items: teams.where((t) => t != a).toList()
                ..addAll([if (b != null && b == a) b!]),
              text: (t) => t.name,
              onChanged: (t) => setState(() => b = t)),
          TextFormField(
            initialValue: oversText,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Overs (1 to 50)'),
            onChanged: (v) => setState(() => oversText = v),
          ),
          const SizedBox(height: 12),
          AppDropdown<Team>(
              label: 'Toss won by',
              value: toss,
              items: _tossItems(),
              text: (t) => t.name,
              onChanged: (t) => setState(() => toss = t)),
          AppDropdown<String>(
              label: 'Elected to',
              value: elected,
              items: const ['Bat', 'Bowl'],
              text: (s) => s,
              onChanged: (s) => setState(() => elected = s)),
          AppButton(
            text: 'Choose opening players',
            onPressed: !ready
                ? null
                : () {
                    final other = toss == a ? b! : a!;
                    final first = elected == 'Bat' ? toss! : other;
                    final second = first == a ? b! : a!;
                    context.read<MatchProvider>().start(first, second, count);
                  },
          ),
        ],
      ),
    );
  }

  List<Team> _tossItems() {
    final items = <Team>[];
    final av = a;
    final bv = b;
    if (av != null) items.add(av);
    if (bv != null) items.add(bv);
    return items;
  }
}

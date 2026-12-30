import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/team.dart';
import '../../providers/match_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_dropdown.dart';

class OpeningPlayersScreen extends StatefulWidget {
  const OpeningPlayersScreen({super.key});

  @override
  State<OpeningPlayersScreen> createState() => _OpeningPlayersScreenState();
}

class _OpeningPlayersScreenState extends State<OpeningPlayersScreen> {
  Player? striker, other, bowler;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<MatchProvider>();
    final m = provider.live!;
    final bat = m.batTeam(m.current).players;
    final bowl = m.bowlTeam(m.current).players;

    Widget pick(
      String label,
      Player? value,
      List<Player> items,
      ValueChanged<Player> onPick,
    ) => AppDropdown<Player>(
      label: label,
      value: value,
      items: items,
      text: (p) => p.name,
      onChanged: (p) => setState(() => onPick(p)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Opening Players')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${m.batTeam(m.current).name} batting'),
          const SizedBox(height: 12),
          pick('Striker', striker, bat, (p) => striker = p),
          pick('Non-striker', other, bat, (p) => other = p),
          pick('Opening bowler', bowler, bowl, (p) => bowler = p),
          AppButton(
            text: 'Start innings',
            onPressed:
                striker == null ||
                    other == null ||
                    bowler == null ||
                    striker == other
                ? null
                : () {
                    provider.add({'k': 'bat', 'id': striker!.id});
                    provider.add({'k': 'bat', 'id': other!.id});
                    provider.add({'k': 'bowl', 'id': bowler!.id});
                  },
          ),
          TextButton(
            onPressed: m.current == 1 ? provider.undo : provider.cancel,
            child: Text(m.current == 1 ? 'Undo last ball' : 'Cancel match'),
          ),
        ],
      ),
    );
  }
}

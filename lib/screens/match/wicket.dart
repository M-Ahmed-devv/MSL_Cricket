import 'package:material_ui/material_ui.dart';
import '../../models/match.dart';
import '../../models/team.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_dropdown.dart';

/// Returns the events to add (the wicket ball, then the next batter).
class WicketScreen extends StatefulWidget {
  const WicketScreen({super.key, required this.match, required this.extra});

  final MatchData match;
  final String extra;

  @override
  State<WicketScreen> createState() => _WicketScreenState();
}

class _WicketScreenState extends State<WicketScreen> {
  late final List<String> ways = switch (widget.extra) {
    'wd' => ['Run out', 'Stumped', 'Hit wicket'],
    '' => ['Bowled', 'Caught', 'LBW', 'Run out', 'Stumped', 'Hit wicket'],
    _ => ['Run out'],
  };
  late String how = ways.first;
  int runs = 0;
  bool nonStrikerOut = false;
  Player? fielder, next;

  @override
  Widget build(BuildContext context) {
    final m = widget.match;
    final s = m.innings(m.current);
    final waiting = m
        .batTeam(m.current)
        .players
        .where((p) => !s.batting.containsKey(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Wicket')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppDropdown<String>(
              label: 'How out',
              value: how,
              items: ways,
              text: (w) => w,
              onChanged: (w) => setState(() => how = w)),
          if (how == 'Run out') ...[
            AppDropdown<bool>(
                label: 'Who is out',
                value: nonStrikerOut,
                items: const [false, true],
                text: (n) => m.nameOf(n ? s.nonStriker : s.striker),
                onChanged: (n) => setState(() => nonStrikerOut = n)),
            AppDropdown<int>(
                label: 'Runs completed',
                value: runs,
                items: const [0, 1, 2, 3],
                text: (r) => '$r',
                onChanged: (r) => setState(() => runs = r)),
          ],
          if (how == 'Caught' || how == 'Run out' || how == 'Stumped')
            AppDropdown<Player>(
                label: 'Fielder',
                value: fielder,
                items: m.bowlTeam(m.current).players,
                text: (p) => p.name,
                onChanged: (p) => setState(() => fielder = p)),
          if (waiting.isNotEmpty)
            AppDropdown<Player>(
                label: 'Next batter',
                value: next,
                items: waiting,
                text: (p) => p.name,
                onChanged: (p) => setState(() => next = p)),
          AppButton(
            text: 'Confirm wicket',
            onPressed: waiting.isNotEmpty && next == null
                ? null
                : () => Navigator.pop(context, <Map<String, dynamic>>[
                      {
                        'k': 'ball',
                        'r': how == 'Run out' ? runs : 0,
                        'x': widget.extra,
                        'how': how,
                        'nonStrikerOut': how == 'Run out' && nonStrikerOut,
                        'fielder': fielder?.id,
                      },
                      if (next != null) {'k': 'bat', 'id': next!.id},
                    ]),
          ),
        ],
      ),
    );
  }
}

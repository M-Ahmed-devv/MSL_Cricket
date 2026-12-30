import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/responsive.dart';
import '../../models/match.dart';
import '../../providers/match_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_dropdown.dart';
import '../../widgets/stats_table.dart';
import 'match_result_screen.dart';
import 'pdf_report_screen.dart';
import 'scorecard_screen.dart';
import 'wicket_screen.dart';

class LiveScoringScreen extends StatefulWidget {
  const LiveScoringScreen({super.key});

  @override
  State<LiveScoringScreen> createState() => _LiveScoringScreenState();
}

class _LiveScoringScreenState extends State<LiveScoringScreen> {
  String extra = '';
  final _runsController = TextEditingController();

  @override
  void dispose() {
    _runsController.dispose();
    super.dispose();
  }

  Future<void> _addRuns(MatchProvider provider) async {
    final form = GlobalKey<FormState>();
    final runs = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Additional runs'),
        content: Form(
          key: form,
          child: TextFormField(
            controller: _runsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Runs'),
            validator: (value) {
              final parsed = int.tryParse(value ?? '');
              return parsed == null || parsed < 5
                  ? 'Enter at least 5 runs'
                  : null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(dialogContext, int.parse(_runsController.text));
              }
            },
            child: const Text('Add runs'),
          ),
        ],
      ),
    );
    if (runs == null || !mounted) return;
    provider.add({'k': 'ball', 'r': runs, 'x': extra, 'how': ''});
    setState(() => extra = '');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MatchProvider>();
    final m = provider.live!;
    final s = m.innings(m.current);
    final over = m.inningsOver;

    Widget choose(String label, List<dynamic> players, String kind) => AppCard(
      child: AppDropdown<String>(
        label: label,
        value: null,
        items: [for (final p in players) p.id as String],
        text: m.nameOf,
        onChanged: (id) => provider.add({'k': kind, 'id': id}),
      ),
    );

    Widget key(
      String text,
      VoidCallback onTap, {
      bool dark = false,
      bool selected = false,
    }) => AppButton(
      text: text,
      onPressed: onTap,
      color: selected
          ? AppColors.blue
          : dark
          ? AppColors.navy
          : AppColors.white,
      textColor: dark || selected ? AppColors.white : AppColors.navy,
    );

    Widget batter(String? id) {
      final b = s.batting[id];
      if (b == null) return const SizedBox.shrink();
      final mark = id == s.striker ? ' *' : '';
      final team = m.playerTeamName(id);
      final name = team.isEmpty ? m.nameOf(id) : '${m.nameOf(id)} ($team)';
      return Text(
        '$name$mark   ${b.runs} (${b.balls})   '
        '4s ${b.fours}   6s ${b.sixes}',
      );
    }

    Widget controls() {
      if (over) {
        final result = m.result;
        return m.current == 0
            ? AppButton(
                text: 'Start second innings',
                onPressed: provider.secondInnings,
              )
            : Column(
                children: [
                  AppCard(child: Text(m.result)),
                  if (result == 'Match tied')
                    AppButton(
                      text: 'Super Over',
                      onPressed: provider.superOver,
                    ),
                  AppButton(
                    text: 'Save result',
                    onPressed: () {
                      final navigator = Navigator.of(context);
                      provider.finish();
                      navigator.push(
                        MaterialPageRoute(
                          builder: (_) => MatchResultScreen(match: m),
                        ),
                      );
                    },
                  ),
                ],
              );
      }
      if (s.striker == null || s.nonStriker == null) {
        return choose(
          'Next batter',
          m
              .batTeam(m.current)
              .players
              .where((p) => !s.batting.containsKey(p.id))
              .toList(),
          'bat',
        );
      }
      if (s.bowler == null) {
        final all = m.bowlTeam(m.current).players;
        return choose(
          'Bowler for this over',
          all.where((p) => p.id != s.lastBowler || all.length < 2).toList(),
          'bowl',
        );
      }
      return GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.7,
        children: [
          for (final e in const {
            'wd': 'Wide',
            'nb': 'No ball',
            'b': 'Bye',
            'lb': 'Leg bye',
          }.entries)
            key(
              e.value,
              () => setState(() => extra = extra == e.key ? '' : e.key),
              dark: true,
              selected: extra == e.key,
            ),
          for (var r = 0; r <= 6; r++)
            key('$r', () {
              provider.add({'k': 'ball', 'r': r, 'x': extra, 'how': ''});
              setState(() => extra = '');
            }),
          key('5+', () => _addRuns(provider), dark: true),
          key('Out', () async {
            final events = await Navigator.push<List<Map<String, dynamic>>>(
              context,
              MaterialPageRoute(
                builder: (_) => WicketScreen(match: m, extra: extra),
              ),
            );
            if (events == null || !mounted) return;
            events.forEach(provider.add);
            setState(() => extra = '');
          }, dark: true),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Live Scoring')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(16),
            ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppColors.white),
          child: Builder(
            builder: (context) {
              final scale = responsiveScale(context);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${s.runs}/${s.wickets}',
                    style: TextStyle(
                      fontSize: 44 * scale,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${m.batTeam(m.current).name}, ${overs(s.balls)} of '
                    '${m.totalOvers} overs',
                  ),
                  if (m.current == 1) ...[
                    Text('Target ${m.innings(0).runs + 1}'),
                    Text('Remaining ${m.innings(0).runs + 1 - s.runs}'),
                  ],
                ],
              );
            },
          ),
          ),
          ),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Batting'),
                batter(s.striker),
                batter(s.nonStriker),
                Text('This over: ${s.thisOver.join(', ')}'),
                Builder(builder: (_) {
                  final lines = m.overTimelines(m.current);
                  final recent = lines.length > 2
                      ? lines.sublist(lines.length - 2)
                      : lines;
                  return Text(
                    recent.isEmpty
                        ? 'Timeline: -'
                        : 'Timeline: ${recent.map((ov) => ov.join(' ')).join(' / ')}',
                  );
                }),
                const Text('Bowling'),
                if (s.bowler != null) Text('Bowler: ${m.nameOf(s.bowler)}'),
                StatsTable(rows: bowlingRows(m, m.current)),
                Text(
                  'Recent: ${m.overTotals(m.current).asMap().entries.map((e) => '${e.key + 1}: ${e.value}').join('   ')}',
                ),
              ],
            ),
          ),
          controls(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ScorecardScreen(match: m)),
                ),
                child: const Text('View scorecard'),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PdfReportScreen(match: m)),
                ),
                child: const Text('Download PDF'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(onPressed: provider.undo, child: const Text('Undo')),
              TextButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (d) => AlertDialog(
                      title: const Text('Cancel this match?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(d, false),
                          child: const Text('No'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(d, true),
                          child: const Text('Yes'),
                        ),
                      ],
                    ),
                  );
                  if (yes == true) provider.cancel();
                },
                child: const Text('Cancel match'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

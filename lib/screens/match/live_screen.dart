import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/match_provider.dart';
import 'live_scoring_screen.dart';
import 'new_match_screen.dart';
import 'opening_players_screen.dart';

/// Shows the right screen for the current state of the match.
class LiveScreen extends StatelessWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MatchProvider>();
    final match = provider.live;
    if (match == null) {
      return NewMatchScreen(key: ValueKey(provider.preset));
    }
    if (match.events[match.current].isEmpty) {
      return OpeningPlayersScreen(key: ValueKey(match.current));
    }
    return const LiveScoringScreen();
  }
}

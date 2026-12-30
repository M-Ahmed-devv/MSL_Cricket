import 'package:material_ui/material_ui.dart';

import '../../core/colors.dart';
import '../../core/responsive.dart';
import '../../models/match.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/stats_table.dart';
import 'pdf_report_screen.dart';
import 'scorecard_screen.dart';

class MatchResultScreen extends StatelessWidget {
  const MatchResultScreen({super.key, required this.match});

  final MatchData match;

  @override
  Widget build(BuildContext context) {
    void open(Widget screen) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

    return Scaffold(
      appBar: AppBar(title: const Text('Match Result')),
      body: Builder(
        builder: (context) {
          final scale = responsiveScale(context);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Text(
                  match.displayResult,
                  style: TextStyle(
                    fontSize: 20 * scale,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (match.superOverOf != null) ...[
                const Text(
                  'Original match (tied)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                AppCard(child: Text(inningsTitle(match.superOverOf!, 0))),
                AppCard(child: Text(inningsTitle(match.superOverOf!, 1))),
                const SizedBox(height: 8),
                const Text(
                  'Super Over',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
              ],
              AppCard(child: Text(inningsTitle(match, 0))),
              AppCard(child: Text(inningsTitle(match, 1))),
              AppButton(
                text: 'View scorecard',
                onPressed: () => open(ScorecardScreen(match: match)),
              ),
              const SizedBox(height: 8),
              AppButton(
                text: 'Download PDF',
                color: AppColors.navy,
                onPressed: () => open(PdfReportScreen(match: match)),
              ),
            ],
          );
        },
      ),
    );
  }
}

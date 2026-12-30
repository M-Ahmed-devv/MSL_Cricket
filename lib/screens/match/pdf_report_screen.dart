import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../models/match.dart';
import '../../services/pdf_service.dart';

class PdfReportScreen extends StatelessWidget {
  const PdfReportScreen({super.key, required this.match});

  final MatchData match;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Match Report PDF')),
      // PdfPreview has its own share and print buttons.
      body: PdfPreview(
        build: (_) => buildMatchPdf(match),
        pdfFileName: 'msl-match-result.pdf',
        canChangePageFormat: false,
        canChangeOrientation: false,
      ),
    );
  }
}

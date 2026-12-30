import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/match.dart';
import '../widgets/stats_table.dart';

Future<Uint8List> buildMatchPdf(MatchData m) async {
  final regular = await rootBundle.load('assets/fonts/Poppins-Regular.ttf');
  final bold = await rootBundle.load('assets/fonts/Poppins-Bold.ttf');
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(
      base: pw.Font.ttf(regular),
      bold: pw.Font.ttf(bold),
    ),
  );
  final title = pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold);

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (_) => [
        pw.Text('Mahar Super League', style: title),
        pw.Text(m.result, style: title),
        for (var i = 0; i < 2; i++) ...[
          pw.SizedBox(height: 14),
          pw.Text(inningsTitle(m, i), style: title),
          pw.TableHelper.fromTextArray(data: battingRows(m, i)),
          pw.Text('Extras: ${m.innings(i).extras}'),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(data: bowlingRows(m, i)),
        ],
      ],
    ),
  );
  return doc.save();
}

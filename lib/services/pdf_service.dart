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

  // If this is a super over match, first show the original tied match
  final matches = <MatchData>[];
  if (m.superOverOf != null) matches.add(m.superOverOf!);
  matches.add(m);

  for (final match in matches) {
    final isSuperOver = match == m && m.superOverOf != null;
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          pw.Text('Mahar Super League', style: title),
          pw.Text(
            isSuperOver ? 'Super Over' : 'Match Result',
            style: title,
          ),
          pw.Text(match.displayResult, style: title),
          for (var i = 0; i < 2; i++) ...[
            pw.SizedBox(height: 14),
            pw.Text(inningsTitle(match, i), style: title),
            pw.TableHelper.fromTextArray(data: battingRows(match, i)),
            pw.Text('Extras: ${match.innings(i).extras}'),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(data: bowlingRows(match, i)),
          ],
        ],
      ),
    );
  }
  return doc.save();
}
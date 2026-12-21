import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../../features/calculator/data/models/history_item_model.dart';

/// Local coordinator for compiling history logs into styled PDF and CSV files and sharing them.
class ExportService {
  /// Compiles mathematical history logs into a styled PDF report and shares it.
  /// Returns `null` on success, or a user-friendly error message on failure.
  Future<String?> exportHistoryToPdf(List<HistoryItemModel> logs) async {
    if (logs.isEmpty) return "No calculation logs available to export.";

    try {
      final pdf = pw.Document();
      final generatedAt = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
      final Map<String, int> methodCounts = {};
      for (final log in logs) {
        final key = log.inputMethod == 'lens' ? 'scanner' : log.inputMethod;
        methodCounts[key] = (methodCounts[key] ?? 0) + 1;
      }

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          footer: (pw.Context context) => pw.Container(
            alignment: pw.Alignment.center,
            padding: const pw.EdgeInsets.only(top: 12),
            decoration: const pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  "VoxCalc • Local, Private & Offline-First",
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
                ),
                pw.Text(
                  "Page ${context.pageNumber} of ${context.pagesCount}",
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
                ),
              ],
            ),
          ),
          build: (pw.Context context) {
            return [
              // Branded Header Banner
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFF0C1222),
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(10)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "VOXCALC REPORT",
                          style: pw.TextStyle(
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                            color: const PdfColor.fromInt(0xFF38BDF8),
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          "Calculation History & Analytics Summary",
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey300,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          "${logs.length} Entries",
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          generatedAt,
                          style: const pw.TextStyle(
                            fontSize: 9,
                            color: PdfColors.grey400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),

              // Method Summary Strip
              if (methodCounts.isNotEmpty)
                pw.Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: methodCounts.entries
                      .map(
                        (e) => pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: pw.BoxDecoration(
                            color: PdfColors.grey100,
                            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                            border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
                          ),
                          child: pw.Text(
                            "${e.key.toUpperCase()}: ${e.value}",
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blueGrey800,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              pw.SizedBox(height: 16),

              // History Table
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey200, width: 0.5),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2.2),
                  1: const pw.FlexColumnWidth(1.5),
                  2: const pw.FlexColumnWidth(3.8),
                  3: const pw.FlexColumnWidth(2.5),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFE0F2FE)),
                    children: [
                      _buildCell("Timestamp", isHeader: true),
                      _buildCell("Method", isHeader: true),
                      _buildCell("Expression", isHeader: true),
                      _buildCell("Result", isHeader: true),
                    ],
                  ),
                  ...List.generate(logs.length, (i) {
                    final log = logs[i];
                    final timeStr = DateFormat('yyyy-MM-dd HH:mm').format(log.timestamp);
                    final method = (log.inputMethod == 'lens' ? 'scanner' : log.inputMethod).toUpperCase();
                    return pw.TableRow(
                      decoration: pw.BoxDecoration(
                        color: i.isEven ? PdfColors.white : const PdfColor.fromInt(0xFFF8FAFC),
                      ),
                      children: [
                        _buildCell(timeStr),
                        _buildCell(method),
                        _buildCell(log.expression),
                        _buildCell(log.result, isBold: true),
                      ],
                    );
                  }),
                ],
              ),
            ];
          },
        ),
      );

      final bytes = await pdf.save();
      final filename = 'VoxCalc_Export_${DateTime.now().millisecondsSinceEpoch}.pdf';

      if (kIsWeb) {
        final xFile = XFile.fromData(
          bytes,
          mimeType: 'application/pdf',
          name: filename,
        );
        await Share.shareXFiles([xFile], text: 'VoxCalc Calculation History Report');
      } else {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/$filename');
        await file.writeAsBytes(bytes);
        await Share.shareXFiles([XFile(file.path)], text: 'VoxCalc Calculation History Report');
      }
      return null;
    } catch (e) {
      return "PDF export failed: $e";
    }
  }

  /// Compiles mathematical history logs into a CSV spreadsheet file and shares it.
  /// Returns `null` on success, or a user-friendly error message on failure.
  Future<String?> exportHistoryToCsv(List<HistoryItemModel> logs) async {
    if (logs.isEmpty) return "No calculation logs available to export.";

    try {
      final buffer = StringBuffer();
      buffer.writeln("ID,Timestamp,InputMethod,Expression,Result");

      for (final log in logs) {
        final timeStr = log.timestamp.toIso8601String();
        final method = log.inputMethod == 'lens' ? 'scanner' : log.inputMethod;
        final sanitizedExpr = log.expression.replaceAll('"', '""');
        final sanitizedRes = log.result.replaceAll('"', '""');

        buffer.writeln('${log.id},"$timeStr","$method","$sanitizedExpr","$sanitizedRes"');
      }

      final filename = 'VoxCalc_Export_${DateTime.now().millisecondsSinceEpoch}.csv';
      if (kIsWeb) {
        final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
        final xFile = XFile.fromData(
          bytes,
          mimeType: 'text/csv',
          name: filename,
        );
        await Share.shareXFiles([xFile], text: 'VoxCalc Calculation History CSV');
      } else {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/$filename');
        await file.writeAsString(buffer.toString());
        await Share.shareXFiles([XFile(file.path)], text: 'VoxCalc Calculation History CSV');
      }
      return null;
    } catch (e) {
      return "CSV export failed: $e";
    }
  }

  static pw.Widget _buildCell(String text, {bool isHeader = false, bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 9 : 8.5,
          fontWeight: (isHeader || isBold) ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? const PdfColor.fromInt(0xFF0C4A6E) : PdfColors.blueGrey900,
        ),
      ),
    );
  }
}

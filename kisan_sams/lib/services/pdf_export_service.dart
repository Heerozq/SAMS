import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

import '../models/crop_record.dart';
import '../models/farm_profile.dart';
import '../models/crop.dart';

class PdfExportService {
  static Future<void> generateAndPrintFarmReport({
    required FarmProfile? profile,
    required List<CropRecord> records,
    required double totalRevenue,
    required double totalExpenses,
  }) async {
    final pdf = pw.Document();

    final fontData = await rootBundle.load('assets/fonts/Inter-Regular.ttf');
    final font = pw.Font.ttf(fontData);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData(defaultTextStyle: pw.TextStyle(font: font, fontSize: 12)),
        build: (pw.Context context) {
          return [
            _buildHeader(),
            pw.SizedBox(height: 20),
            if (profile != null) _buildFarmProfile(profile),
            pw.SizedBox(height: 20),
            _buildFinancialSummary(totalRevenue, totalExpenses),
            pw.SizedBox(height: 20),
            _buildCropHistoryTable(records),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Farm_Report_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf',
    );
  }

  static pw.Widget _buildHeader() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Kisan SAMS: Farm Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.green800)),
        pw.SizedBox(height: 4),
        pw.Text('Generated on: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
        pw.Divider(color: PdfColors.green800),
      ],
    );
  }

  static pw.Widget _buildFarmProfile(FarmProfile profile) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        color: PdfColors.grey100,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Farm Profile Data', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('State/Location: ${profile.state}'),
                  pw.Text('Farm Size: ${profile.landAreaAcres} Acres'),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Soil Type: ${profile.soilType != null ? profile.soilType!.displayName : "Unknown"}'),
                  pw.Text('Irrigation: ${profile.irrigationSource != null ? profile.irrigationSource!.displayName : "Unknown"}'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFinancialSummary(double rev, double exp) {
    final profit = rev - exp;
    final isProfit = profit >= 0;
    
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryBox('Total Revenue', 'INR ${rev.toStringAsFixed(0)}', PdfColors.green700),
          _buildSummaryBox('Total Expenses', 'INR ${exp.toStringAsFixed(0)}', PdfColors.red700),
          _buildSummaryBox(
            isProfit ? 'Net Profit' : 'Net Loss',
            'INR ${profit.abs().toStringAsFixed(0)}',
            isProfit ? PdfColors.green700 : PdfColors.red700,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryBox(String title, String value, PdfColor valueColor) {
    return pw.Column(
      children: [
        pw.Text(title, style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 12)),
        pw.SizedBox(height: 4),
        pw.Text(value, style: pw.TextStyle(color: valueColor, fontWeight: pw.FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  static pw.Widget _buildCropHistoryTable(List<CropRecord> records) {
    final headers = ['Crop', 'Status', 'Planted', 'Harvested', 'Revenue', 'Expenses'];
    
    final data = records.map((record) {
      final isHarvested = record.isHarvested;
      return [
        record.cropName,
        isHarvested ? 'Harvested' : 'Active',
        DateFormat('dd MMM yy').format(record.sowingDate),
        isHarvested && record.harvestDate != null ? DateFormat('dd MMM yy').format(record.harvestDate!) : '-',
        isHarvested && record.revenue != null ? 'INR ${record.revenue}' : '-',
        'INR ${record.totalExpenses}',
      ];
    }).toList();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Crop Records & History', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: headers,
          data: data,
          border: pw.TableBorder.all(color: PdfColors.grey300),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.green800),
          cellHeight: 30,
          cellAlignments: {
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.center,
            2: pw.Alignment.center,
            3: pw.Alignment.center,
            4: pw.Alignment.centerRight,
            5: pw.Alignment.centerRight,
          },
        ),
      ],
    );
  }
}

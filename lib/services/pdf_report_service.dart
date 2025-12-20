// lib/services/pdf_report_service.dart
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/symptom_report.dart';

class PDFReportService {
  static Future<void> generateAndDownloadReport(SymptomReport report) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildHeader(report),
                pw.SizedBox(height: 20),
                _buildPatientInfo(report),
                pw.SizedBox(height: 20),
                _buildSymptomsSection(report),
                pw.SizedBox(height: 20),
                _buildAnalysisSection(report),
                pw.SizedBox(height: 20),
                _buildRecommendationsSection(report),
                if (_hasMedicines(report)) ...[
                  pw.SizedBox(height: 20),
                  _buildMedicinesSection(report),
                ],
                if (_hasRemedies(report)) ...[
                  pw.SizedBox(height: 20),
                  _buildRemediesSection(report),
                ],
              ],
            );
          },
        ),
      );

      // Save and share the PDF
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
      );
    } catch (e) {
      throw Exception('PDF generation failed: $e');
    }
  }

  static pw.Widget _buildHeader(SymptomReport report) {
    return pw.Column(
      children: [
        pw.Text(
          'AI HEALTH ANALYSIS REPORT',
          style: pw.TextStyle(
            fontSize: 20,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          'Report ID: ${report.reportId}',
          style: const pw.TextStyle(fontSize: 12),
        ),
        pw.Text(
          'Generated: ${_formatDate(report.timestamp)}',
          style: const pw.TextStyle(fontSize: 12),
        ),
        pw.Text(
          'Location: ${report.location}',
          style: const pw.TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  static pw.Widget _buildPatientInfo(SymptomReport report) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blue),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'PATIENT INFORMATION',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            children: [
              pw.Text('Age: ${report.patientAge}'),
              pw.SizedBox(width: 20),
              pw.Text('Gender: ${report.patientGender}'),
            ],
          ),
          if (report.patientName != null && report.patientName!.isNotEmpty)
            pw.Text('Name: ${report.patientName}'),
        ],
      ),
    );
  }

  static pw.Widget _buildSymptomsSection(SymptomReport report) {
    final activeSymptoms = report.selectedSymptoms.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'REPORTED SYMPTOMS',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          ...activeSymptoms.map((symptom) =>
              pw.Text('• $symptom')
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Total: ${activeSymptoms.length} symptoms',
            style: const pw.TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildAnalysisSection(SymptomReport report) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.purple),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'AI ANALYSIS',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.purple,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            report.analysisSummary,
            style: const pw.TextStyle(fontSize: 12),
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            color: _getRiskColor(report.riskLevel),
            child: pw.Text(
              'RISK LEVEL: ${report.riskLevel}',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildRecommendationsSection(SymptomReport report) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.amber),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'RECOMMENDATIONS',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.amber,
            ),
          ),
          pw.SizedBox(height: 8),
          ...report.recommendations.asMap().entries.map((entry) =>
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Text('${entry.key + 1}. ${entry.value}'),
              )
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildMedicinesSection(SymptomReport report) {
    final medicines = report.deepSeekAnalysis['recommended_medicines'] ?? [];

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.green),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'MEDICATION GUIDANCE',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green,
            ),
          ),
          pw.SizedBox(height: 8),
          if (medicines.isEmpty)
            pw.Text('No specific medications recommended at this time.')
          else
            ...medicines.map((medicine) =>
                pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 8),
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.green),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        medicine['name'] ?? 'Medicine',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      if (medicine['purpose'] != null)
                        pw.Text(
                          'Purpose: ${medicine['purpose']}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      if (medicine['usage'] != null)
                        pw.Text(
                          'Usage: ${medicine['usage']}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                    ],
                  ),
                )
            ).toList(),
        ],
      ),
    );
  }

  static pw.Widget _buildRemediesSection(SymptomReport report) {
    final remedies = report.deepSeekAnalysis['home_remedies'] ?? [];

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.orange),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'WELLNESS SUGGESTIONS',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.orange,
            ),
          ),
          pw.SizedBox(height: 8),
          if (remedies.isEmpty)
            pw.Text('No specific wellness suggestions at this time.')
          else
            ...remedies.map((remedy) =>
                pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 8),
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.orange),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        remedy['name'] ?? 'Remedy',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      if (remedy['benefits'] != null)
                        pw.Text(
                          'Benefits: ${remedy['benefits']}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      if (remedy['preparation'] != null)
                        pw.Text(
                          'Preparation: ${remedy['preparation']}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                    ],
                  ),
                )
            ).toList(),
        ],
      ),
    );
  }

  static bool _hasMedicines(SymptomReport report) {
    final medicines = report.deepSeekAnalysis['recommended_medicines'] ?? [];
    return medicines.isNotEmpty;
  }

  static bool _hasRemedies(SymptomReport report) {
    final remedies = report.deepSeekAnalysis['home_remedies'] ?? [];
    return remedies.isNotEmpty;
  }

  static PdfColor _getRiskColor(String riskLevel) {
    switch (riskLevel.toUpperCase()) {
      case 'HIGH':
        return PdfColors.red;
      case 'MEDIUM':
        return PdfColors.orange;
      case 'LOW':
        return PdfColors.green;
      default:
        return PdfColors.grey;
    }
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} • ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
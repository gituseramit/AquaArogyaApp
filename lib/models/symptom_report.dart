// lib/models/symptom_report.dart
class SymptomReport {
  final String reportId;
  final DateTime timestamp;
  final Map<String, bool> selectedSymptoms;
  final String riskLevel;
  final String analysisSummary;
  final List<String> recommendations;
  final Map<String, dynamic> deepSeekAnalysis;
  final String location;
  final String patientAge;
  final String patientGender;

  SymptomReport({
    required this.reportId,
    required this.timestamp,
    required this.selectedSymptoms,
    required this.riskLevel,
    required this.analysisSummary,
    required this.recommendations,
    required this.deepSeekAnalysis,
    required this.location,
    required this.patientAge,
    required this.patientGender, String? patientName,
  });

  get patientName => null;

  get id => null;

  get symptoms => null;

  Map<String, dynamic> toJson() {
    return {
      'report_id': reportId,
      'timestamp': timestamp.toIso8601String(),
      'selected_symptoms': selectedSymptoms,
      'risk_level': riskLevel,
      'analysis_summary': analysisSummary,
      'recommendations': recommendations,
      'deepseek_analysis': deepSeekAnalysis,
      'location': location,
      'patient_age': patientAge,
      'patient_gender': patientGender,
    };
  }
}
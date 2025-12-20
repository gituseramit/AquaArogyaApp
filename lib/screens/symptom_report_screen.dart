// lib/screens/symptom_report_screen.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../models/symptom_report.dart';
import '../services/deepseek_service.dart';
import '../services/pdf_report_service.dart';
import '../services/doctor_service.dart';

class SymptomReportScreen extends StatefulWidget {
  final Map<String, bool> selectedSymptoms;
  final String location;
  final String patientAge;
  final String patientGender;
  final String? patientName;

  const SymptomReportScreen({
    super.key,
    required this.selectedSymptoms,
    required this.location,
    required this.patientAge,
    required this.patientGender,
    this.patientName, required List symptoms, required Map deepSeekAnalysis, required DateTime timestamp, required Map deepSe, required List symptomsekAnalysis,
  });

  @override
  State<SymptomReportScreen> createState() => _SymptomReportScreenState();
}

class _SymptomReportScreenState extends State<SymptomReportScreen> {
  late SymptomReport _report;
  bool _isLoading = true;
  bool _isGeneratingPDF = false;
  List<dynamic> _nearbyDoctors = [];
  bool _isLoadingDoctors = false;
  Map<String, dynamic> _medicalResources = {};
  bool _isFallbackMode = false;

  @override
  void initState() {
    super.initState();
    _generateReport();
    _fetchNearbyDoctors();
  }

  Future<void> _generateReport() async {
    try {
      setState(() => _isLoading = true);

      // Get active symptoms list
      final activeSymptoms = widget.selectedSymptoms.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      // Generate dynamic analysis using DeepSeek API
      final analysisData = await DeepSeekService.generateDynamicAnalysis(
        symptoms: activeSymptoms,
        location: widget.location,
        age: widget.patientAge,
        gender: widget.patientGender,
        patientName: widget.patientName,
      );

      if (!mounted) return;

      setState(() {
        _report = SymptomReport(
          reportId: 'AR${DateTime.now().millisecondsSinceEpoch}',
          timestamp: DateTime.now(),
          selectedSymptoms: widget.selectedSymptoms,
          riskLevel: (analysisData['risk_level'] ?? 'MEDIUM').toString().toUpperCase(),
          analysisSummary: analysisData['analysis_summary'] ?? 'Analysis completed successfully.',
          recommendations: List<String>.from(analysisData['recommendations'] ?? []),
          deepSeekAnalysis: analysisData,
          location: widget.location,
          patientAge: widget.patientAge,
          patientGender: widget.patientGender,
          patientName: widget.patientName,
        );

        // Use only dynamically generated content from DeepSeek
        _medicalResources = {
          'medicines': analysisData['recommended_medicines'] ?? [],
          'home_remedies': analysisData['home_remedies'] ?? [],
          'precautions': analysisData['precautions'] ?? [],
          'lifestyle_advice': analysisData['lifestyle_advice'] ?? [],
        };

        _isFallbackMode = false;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _report = _createFallbackReport();
        // No fallback medicines or remedies - only basic recommendations
        _medicalResources = {
          'medicines': [],
          'home_remedies': [],
          'precautions': ['Consult a healthcare professional'],
          'lifestyle_advice': ['Get adequate rest and stay hydrated'],
        };
        _isFallbackMode = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchNearbyDoctors() async {
    if (!mounted) return;
    setState(() => _isLoadingDoctors = true);

    try {
      final doctors = await DoctorService.getNearbyDoctors(widget.location);
      if (!mounted) return;
      setState(() {
        _nearbyDoctors = doctors;
        _isLoadingDoctors = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _nearbyDoctors = [];
        _isLoadingDoctors = false;
      });
    }
  }

  SymptomReport _createFallbackReport() {
    final activeSymptoms = widget.selectedSymptoms.entries
        .where((entry) => entry.value)
        .length;
    final risk = activeSymptoms >= 3 ? 'HIGH' : activeSymptoms >= 1 ? 'MEDIUM' : 'LOW';

    return SymptomReport(
      reportId: 'AR${DateTime.now().millisecondsSinceEpoch}',
      timestamp: DateTime.now(),
      selectedSymptoms: widget.selectedSymptoms,
      riskLevel: risk,
      analysisSummary: 'AI analysis temporarily unavailable. Please consult a healthcare professional for proper diagnosis.',
      recommendations: [
        'Consult a qualified doctor as soon as possible',
        'Stay hydrated and take adequate rest',
        'Monitor your symptoms closely',
        'Avoid self-medication without professional advice',
        'Seek emergency care if symptoms worsen',
      ],
      deepSeekAnalysis: {},
      location: widget.location,
      patientAge: widget.patientAge,
      patientGender: widget.patientGender,
      patientName: widget.patientName,
    );
  }

  Future<void> _downloadPDFReport() async {
    setState(() => _isGeneratingPDF = true);
    try {
      await PDFReportService.generateAndDownloadReport(_report);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF Report Downloaded Successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to download PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isGeneratingPDF = false);
    }
  }

  void _openMaps(String address) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening Maps: $address')),
    );
  }

  void _callDoctor(String phone) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Calling: $phone')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFE),
      appBar: AppBar(
        title: const Text('Arogya AI Report'),
        backgroundColor: const Color(0xFF0066CC),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _isGeneratingPDF ? null : _downloadPDFReport,
            icon: _isGeneratingPDF
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : const Icon(Icons.download_rounded),
            tooltip: 'Download PDF',
          ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingState()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildReportHeader(),
            const SizedBox(height: 24),
            _buildRiskCard(),
            const SizedBox(height: 20),
            _buildSymptomsCard(),
            const SizedBox(height: 20),
            _buildAnalysisCard(),
            const SizedBox(height: 20),
            _buildDoctorsCard(),
            const SizedBox(height: 20),
            if ((_medicalResources['medicines'] as List).isNotEmpty)
              _buildMedicinesCard(),
            if ((_medicalResources['home_remedies'] as List).isNotEmpty)
              _buildHomeRemediesCard(),
            const SizedBox(height: 20),
            _buildRecommendationsCard(),
            const SizedBox(height: 30),
            _buildDownloadButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SpinPerfect(
          infinite: true,
          child: const Icon(
            Icons.health_and_safety,
            size: 80,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 30),
        const Text(
          'AI Analyzing Your Symptoms...',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text(
          'Generating personalized analysis and recommendations',
          style: TextStyle(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );

  Widget _buildReportHeader() => FadeInDown(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.medical_information,
              size: 50,
              color: Colors.blue,
            ),
            const SizedBox(height: 12),
            const Text(
              'AI HEALTH ANALYSIS REPORT',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Report ID: ${_report.reportId}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Generated: ${_formatDate(_report.timestamp)}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Location: ${_report.location}',
              style: const TextStyle(fontSize: 12),
            ),
            if (_report.patientName != null) ...[
              const SizedBox(height: 8),
              Text(
                'Patient: ${_report.patientName}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _buildRiskCard() {
    final risk = _report.riskLevel;
    final (color, icon, title, message) = risk == 'HIGH'
        ? (
    Colors.red,
    Icons.warning_amber_rounded,
    'HIGH RISK',
    'Seek immediate medical attention'
    )
        : risk == 'MEDIUM'
        ? (
    Colors.orange,
    Icons.info,
    'MEDIUM RISK',
    'Consult doctor soon'
    )
        : (
    Colors.green,
    Icons.check_circle,
    'LOW RISK',
    'Continue monitoring symptoms'
    );

    return FadeInLeft(
      child: Card(
        color: color.withValues(alpha: 0.1),
        child: ListTile(
          leading: Icon(icon, size: 40, color: color),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
          subtitle: Text(message),
        ),
      ),
    );
  }

  Widget _buildSymptomsCard() => FadeInRight(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'REPORTED SYMPTOMS',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...widget.selectedSymptoms.entries
                .where((e) => e.value)
                .map(
                  (e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.circle,
                      size: 8,
                      color: Colors.blue,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        e.key,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            Text(
              '${widget.selectedSymptoms.values.where((v) => v).length} symptoms reported',
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildAnalysisCard() => FadeInUp(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.psychology, color: Colors.purple),
                SizedBox(width: 8),
                Text(
                  'AI ANALYSIS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _report.analysisSummary,
                style: const TextStyle(
                  height: 1.5,
                  fontSize: 14,
                ),
              ),
            ),
            if (_isFallbackMode)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Using basic guidance (AI service temporarily unavailable)',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.orange,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _buildDoctorsCard() => FadeInUp(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.local_hospital, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  'NEARBY HEALTHCARE FACILITIES',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isLoadingDoctors)
              const Center(child: CircularProgressIndicator())
            else if (_nearbyDoctors.isEmpty)
              const Text('Searching for nearby doctors...')
            else
              ..._nearbyDoctors.take(3).map((d) => _buildDoctorTile(d)),
          ],
        ),
      ),
    ),
  );

  Widget _buildDoctorTile(Map<String, dynamic> doctor) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      leading: const Icon(Icons.medical_services, color: Colors.red),
      title: Text(
        doctor['name'] ?? 'Healthcare Provider',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${doctor['specialization'] ?? 'General Practice'}'),
          Text('${doctor['distance'] ?? 'Nearby'} • ${doctor['hospital'] ?? 'Medical Center'}'),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.directions, color: Colors.blue),
            onPressed: () => _openMaps(doctor['address'] ?? ''),
          ),
          IconButton(
            icon: const Icon(Icons.phone, color: Colors.green),
            onPressed: () => _callDoctor(doctor['phone'] ?? ''),
          ),
        ],
      ),
    ),
  );

  Widget _buildMedicinesCard() => FadeInUp(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.medication, color: Colors.green),
                const SizedBox(width: 8),
                const Text(
                  'MEDICATION GUIDANCE',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (!_isFallbackMode) const Spacer(),
                if (!_isFallbackMode)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'AI GENERATED',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ...(_medicalResources['medicines'] as List).map((medicine) => _buildMedicineTile(medicine)),
          ],
        ),
      ),
    ),
  );

  Widget _buildHomeRemediesCard() => FadeInUp(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.spa, color: Colors.orange),
                const SizedBox(width: 8),
                const Text(
                  'WELLNESS SUGGESTIONS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (!_isFallbackMode) const Spacer(),
                if (!_isFallbackMode)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'AI GENERATED',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ...(_medicalResources['home_remedies'] as List).map((remedy) => _buildRemedyTile(remedy)),
          ],
        ),
      ),
    ),
  );

  Widget _buildMedicineTile(Map<String, dynamic> medicine) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.green.shade50,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          medicine['name'] ?? 'Medication',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        if (medicine['hindi_name'] != null) ...[
          Text(
            medicine['hindi_name'],
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
        const SizedBox(height: 4),
        if (medicine['purpose'] != null)
          Text(
            medicine['purpose'],
            style: const TextStyle(fontSize: 13),
          ),
        if (medicine['usage'] != null) ...[
          const SizedBox(height: 4),
          Text(
            'Usage: ${medicine['usage']}',
            style: const TextStyle(fontSize: 12),
          ),
        ],
        if (medicine['hindi_usage'] != null)
          Text(
            medicine['hindi_usage'],
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
      ],
    ),
  );

  Widget _buildRemedyTile(Map<String, dynamic> remedy) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.orange.shade50,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          remedy['name'] ?? 'Wellness Tip',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        if (remedy['hindi_name'] != null) ...[
          Text(
            remedy['hindi_name'],
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
        const SizedBox(height: 4),
        if (remedy['benefits'] != null)
          Text(
            'Benefits: ${remedy['benefits']}',
            style: const TextStyle(fontSize: 13),
          ),
        if (remedy['preparation'] != null) ...[
          const SizedBox(height: 4),
          Text(
            'Preparation: ${remedy['preparation']}',
            style: const TextStyle(fontSize: 12),
          ),
        ],
        if (remedy['hindi_preparation'] != null)
          Text(
            remedy['hindi_preparation'],
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
      ],
    ),
  );

  Widget _buildRecommendationsCard() => FadeInUp(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.amber),
                SizedBox(width: 8),
                Text(
                  'RECOMMENDATIONS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._report.recommendations.asMap().entries.map(
                  (e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${e.key + 1}. ',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        e.value,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildDownloadButton() => ElasticIn(
    child: SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _isGeneratingPDF ? null : _downloadPDFReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
        ),
        icon: _isGeneratingPDF
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        )
            : const Icon(Icons.picture_as_pdf),
        label: Text(
          _isGeneratingPDF
              ? 'Generating PDF...'
              : 'Download Full Report (PDF)',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
  );

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} • ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
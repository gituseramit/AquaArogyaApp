// Enhanced symptom_reporting_screen.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../screens/symptom_report_screen.dart';
import '../services/location_service.dart';
import '../widgets/futuristic_bottom_nav.dart';

class SymptomReportingScreen extends StatefulWidget {
  const SymptomReportingScreen({super.key});

  @override
  State<SymptomReportingScreen> createState() => _SymptomReportingScreenState();
}

class _SymptomReportingScreenState extends State<SymptomReportingScreen> {
  final List<Map<String, String>> symptoms = [
    {'english': 'Fever', 'hindi': 'बुखार', 'bengali': 'জ্বর'},
    {'english': 'Diarrhea', 'hindi': 'दस्त', 'bengali': 'ডায়রিয়া'},
    {'english': 'Vomiting', 'hindi': 'उल्टी', 'bengali': 'বমি'},
    {'english': 'Nausea', 'hindi': 'मतली', 'bengali': 'বমি বমি ভাব'},
    {'english': 'Stomach Pain', 'hindi': 'पेट दर्द', 'bengali': 'পেট ব্যথা'},
    {'english': 'Body Aches', 'hindi': 'शरीर में दर्द', 'bengali': 'শরীরে ব্যথা'},
    {'english': 'Fatigue', 'hindi': 'थकान', 'bengali': 'ক্লান্তি'},
    {'english': 'Dehydration', 'hindi': 'निर्जलीकरण', 'bengali': 'পানিশূন্যতা'},
    {'english': 'Headache', 'hindi': 'सिरदर्द', 'bengali': 'মাথাব্যথা'},
    {'english': 'Loss of Appetite', 'hindi': 'भूख न लगना', 'bengali': 'ক্ষুধা হ্রাস'},
  ];

  final Map<String, bool> selectedSymptoms = {};
  final TextEditingController _customSymptomController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  bool isLoading = false;

  // Location variables
  final LocationService _locationService = LocationService();
  String _currentAddress = 'Fetching location...';
  String _coordinates = 'Lat: --, Long: --';
  bool _isLoadingLocation = true;

  bool get _isLoading => isLoading;

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    try {
      if (!mounted) return;
      setState(() {
        _isLoadingLocation = true;
      });

      final locationData = await _locationService.getCurrentLocation();

      if (!mounted) return;
      setState(() {
        _currentAddress = locationData['address'] ?? 'Address not available';
        _coordinates = 'Lat: ${locationData['latitude']?.toStringAsFixed(4) ?? '--'}, '
            'Long: ${locationData['longitude']?.toStringAsFixed(4) ?? '--'}';
        _isLoadingLocation = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _currentAddress = 'Unable to fetch location';
        _coordinates = 'Lat: --, Long: --';
        _isLoadingLocation = false;
      });
    }
  }

  void _addCustomSymptom() {
    final symptom = _customSymptomController.text.trim();
    if (symptom.isNotEmpty) {
      setState(() {
        selectedSymptoms[symptom] = true;
        _customSymptomController.clear();
      });
    }
  }

  void _showReport() {
    final selectedCount = selectedSymptoms.values.where((v) => v).length;

    if (selectedCount == 0) {
      _showNoSymptomsDialog();
      return;
    }

    if (_ageController.text.isEmpty || _genderController.text.isEmpty) {
      _showPatientInfoDialog();
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SymptomReportScreen(
          selectedSymptoms: selectedSymptoms,
          location: _currentAddress,
          patientAge: _ageController.text,
          patientGender: _genderController.text, symptoms: const [], deepSeekAnalysis: const {}, timestamp: DateTime.now(), deepSe: {}, symptomsekAnalysis: [],
        ),
      ),
    );
  }

  void _showNoSymptomsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No Symptoms Selected'),
        content: const Text('Please select at least one symptom to generate a detailed report.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPatientInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Patient Information Required'),
        content: const Text('Please enter your age and gender for personalized analysis.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = selectedSymptoms.values.where((v) => v).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFE),
      bottomNavigationBar: FuturisticBottomNav(
        currentIndex: 1,
        onTap: (index) {},
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF0066CC),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Symptom Checker'),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0066CC), Color(0xFF004499)],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Patient Information Section
                  _buildPatientInfoSection(),
                  const SizedBox(height: 24),

                  // Custom Symptom Input
                  _buildCustomSymptomInput(),
                  const SizedBox(height: 24),

                  // Symptoms Grid
                  _buildSymptomsGrid(),
                  const SizedBox(height: 32),

                  // Action Buttons
                  _buildActionButtons(selectedCount),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
      ),
      child: Column(
        children: [
          const Text('Patient Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ageController,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _genderController,
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomSymptomInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
      ),
      child: Column(
        children: [
          const Text('Add Custom Symptoms', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customSymptomController,
                  decoration: const InputDecoration(
                    hintText: 'Enter symptom not listed...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _addCustomSymptom,
                child: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomsGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Symptoms', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 3,
          ),
          itemCount: symptoms.length,
          itemBuilder: (context, index) {
            final symptom = symptoms[index];
            final isSelected = selectedSymptoms[symptom['english']!] ?? false;
            return _buildSymptomChip(symptom, isSelected);
          },
        ),
      ],
    );
  }

  Widget _buildSymptomChip(Map<String, String> symptom, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedSymptoms[symptom['english']!] = !isSelected;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300, width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(symptom['english']!, style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.blue : Colors.blueGrey.shade800,
              )),
              Text(symptom['hindi']!, style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.blue.shade600 : Colors.blueGrey.shade600,
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(int selectedCount) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _showReport,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0066CC),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: _isLoading
                ? const CircularProgressIndicator()
                : const Text('Generate AI Report', style: TextStyle(fontSize: 16)),
          ),
        ),
      ],
    );
  }
}
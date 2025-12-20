// screens/alert_screen.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../services/location_service.dart';
import '../widgets/futuristic_bottom_nav.dart';

class AlertScreen extends StatefulWidget {
  const AlertScreen({super.key});

  @override
  State<AlertScreen> createState() => _AlertScreenState();
}

class _AlertScreenState extends State<AlertScreen> {
  final LocationService _locationService = LocationService();

  // Mock data for demonstration
  bool _isAreaSafe = true;
  bool _isLoading = true;
  String _currentAddress = 'Fetching location...';
  String _alertLevel = 'Low Risk';
  Color _backgroundColor = Colors.white;
  Color _textColor = Colors.black;

  final List<Map<String, dynamic>> _hotspots = [
    {
      'name': 'Lakhtman Area',
      'risk': 'High',
      'distance': '2.3 km',
      'cases': 15,
      'reason': 'Flood contamination'
    },
    {
      'name': 'Sungkornan Village',
      'risk': 'Medium',
      'distance': '5.7 km',
      'cases': 8,
      'reason': 'Well water contamination'
    },
    {
      'name': 'Dizinya River Area',
      'risk': 'High',
      'distance': '8.1 km',
      'cases': 12,
      'reason': 'River water pollution'
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkAreaSafety();
  }

  Future<void> _checkAreaSafety() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call to check area safety
    await Future.delayed(const Duration(seconds: 2));

    try {
      final locationData = await _locationService.getCurrentLocation();

      // Mock safety check - in real app, this would call an API
      final isSafe = _mockSafetyCheck(locationData);

      if (!mounted) return;
      setState(() {
        _isAreaSafe = isSafe;
        _currentAddress = locationData['address'] ?? 'Address not available';
        _isLoading = false;
        _updateUIForSafetyStatus(isSafe);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _currentAddress = 'Unable to fetch location';
      });
    }
  }

  bool _mockSafetyCheck(Map<String, dynamic> locationData) {
    // Mock logic - in real app, this would be based on actual data
    // For demo, we'll randomly determine safety status
    final random = DateTime.now().millisecond % 3;
    return random == 0; // 1 in 3 chance of being unsafe for demo
  }

  void _updateUIForSafetyStatus(bool isSafe) {
    if (isSafe) {
      _backgroundColor = Colors.white;
      _textColor = Colors.black;
      _alertLevel = 'Low Risk';
    } else {
      _backgroundColor = Colors.red.shade900;
      _textColor = Colors.white;
      _alertLevel = 'HIGH RISK - HOTSPOT';
    }
  }

  void _refreshSafetyStatus() {
    _checkAreaSafety();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 1000),
        color: _backgroundColor,
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),

              // Safety Status Card
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildSafetyStatusCard(),
                      const SizedBox(height: 24),

                      if (!_isAreaSafe) ...[
                        _buildHotspotAlert(),
                        const SizedBox(height: 24),
                      ],

                      _buildNearbyHotspots(),
                      const SizedBox(height: 24),

                      _buildSafetyTips(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FuturisticBottomNav(
        currentIndex: 4,
        onTap: (index) {
          // Navigation handled in the widget
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isAreaSafe ? Colors.green : Colors.red,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            _isAreaSafe ? Icons.security : Icons.warning,
            color: Colors.white,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isAreaSafe ? 'Area is SAFE' : 'HOTSPOT ALERT!',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  _currentAddress,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _isLoading ? null : _refreshSafetyStatus,
            icon: _isLoading
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyStatusCard() {
    return FadeInUp(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _isAreaSafe ? Colors.green.shade50 : Colors.red.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isAreaSafe ? Colors.green.shade200 : Colors.red.shade200,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _isAreaSafe ? Colors.green : Colors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _isAreaSafe ? Colors.green.withValues(alpha: 0.4) : Colors.red.withValues(alpha: 0.4),
                    blurRadius: 15,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                _isAreaSafe ? Icons.check_circle : Icons.warning,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _alertLevel,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _isAreaSafe ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isAreaSafe
                  ? 'Your area has low risk of waterborne diseases. Continue practicing good hygiene.'
                  : 'HIGH RISK AREA! Multiple water contamination cases reported nearby.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: _textColor,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            if (!_isAreaSafe)
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/appointment');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('Book Medical Camp Visit'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotspotAlert() {
    return FadeInUp(
      delay: const Duration(milliseconds: 200),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.red.shade600),
                const SizedBox(width: 8),
                const Text(
                  'Immediate Action Required',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Your area has been identified as a waterborne disease hotspot. '
                  'Take immediate precautions:',
              style: TextStyle(
                color: Colors.red.shade800,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            ...[
              'Boil all drinking water for 5+ minutes',
              'Avoid using well/tap water directly',
              'Use bottled water for cooking',
              'Wash hands frequently with soap',
              'Seek medical help if symptoms appear',
            ].map((tip) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error, color: Colors.red.shade600, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tip,
                      style: TextStyle(
                        color: Colors.red.shade800,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildNearbyHotspots() {
    return FadeInUp(
      delay: const Duration(milliseconds: 400),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nearby Hotspots',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 12),
          ..._hotspots.map((hotspot) => _buildHotspotCard(hotspot)).toList(),
        ],
      ),
    );
  }

  Widget _buildHotspotCard(Map<String, dynamic> hotspot) {
    Color riskColor;
    switch (hotspot['risk']) {
      case 'High':
        riskColor = Colors.red;
        break;
      case 'Medium':
        riskColor = Colors.orange;
        break;
      default:
        riskColor = Colors.yellow;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isAreaSafe ? Colors.white : Colors.red.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: riskColor.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 60,
            decoration: BoxDecoration(
              color: riskColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hotspot['name'],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _textColor,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: riskColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: riskColor),
                      ),
                      child: Text(
                        hotspot['risk'],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: riskColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${hotspot['distance']} away • ${hotspot['cases']} cases',
                  style: TextStyle(
                    color: _textColor.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hotspot['reason'],
                  style: TextStyle(
                    color: _textColor.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyTips() {
    return FadeInUp(
      delay: const Duration(milliseconds: 600),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _isAreaSafe ? Colors.blue.shade50 : Colors.orange.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isAreaSafe ? Colors.blue.shade200 : Colors.orange.shade200,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.safety_check,
                  color: _isAreaSafe ? Colors.blue : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Safety Guidelines',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _isAreaSafe ? Colors.blue : Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...[
              'Always boil water before drinking',
              'Use water filters regularly',
              'Store water in clean containers',
              'Wash hands before eating',
              'Report any water issues immediately',
            ].map((tip) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: _isAreaSafe ? Colors.blue : Colors.orange,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tip,
                      style: TextStyle(
                        color: _textColor,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }
}
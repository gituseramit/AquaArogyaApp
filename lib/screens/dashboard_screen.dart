import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../services/location_service.dart';
import '../widgets/futuristic_bottom_nav.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _staggerController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;
  late Animation<double> _bounceAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _waveAnimation;
  late Animation<double> _staggerAnimation;

  int _selectedHour = 8;

  // Location variables
  final LocationService _locationService = LocationService();
  String _currentAddress = 'Fetching location...';
  String _coordinates = 'Lat: --, Long: --';
  bool _isLoadingLocation = true;
  String _locationError = '';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );

    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Initialize all animations first
    _initializeAnimations();

    _controller.forward();
    _staggerController.forward();
    _fetchCurrentLocation();
  }

  void _initializeAnimations() {
    // Main entrance animations
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutQuart),
      ),
    );

    _slideAnimation = Tween<double>(begin: 80.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.8, curve: Curves.easeOutBack),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 1.0, curve: Curves.elasticOut),
      ),
    );

    _colorAnimation = ColorTween(
      begin: Colors.blueGrey,
      end: Colors.blue.shade50,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    // Anime.js-style bounce effect
    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.bounceOut),
      ),
    );

    // Rotate animation for refresh icons
    _rotateAnimation = Tween<double>(begin: 0.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Wave animation for background elements
    _waveAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 1.0, curve: Curves.easeInOutSine),
      ),
    );

    // Stagger animation for list items
    _staggerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _staggerController,
        curve: Curves.easeOutQuart,
      ),
    );
  }

  Future<void> _fetchCurrentLocation() async {
    try {
      if (!mounted) return;
      setState(() {
        _isLoadingLocation = true;
        _locationError = '';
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
        _locationError = e.toString();
        _currentAddress = 'Unable to fetch location';
        _coordinates = 'Lat: --, Long: --';
        _isLoadingLocation = false;
      });
    }
  }

  void _refreshData() {
    setState(() {
      _fetchCurrentLocation();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Modern Header with enhanced animations
              FadeInDown(
                duration: const Duration(milliseconds: 600),
                child: _buildModernHeader(),
              ),
              const SizedBox(height: 24),

              // Water Quality Chart with futuristic animations
              FadeInLeft(
                delay: const Duration(milliseconds: 200),
                duration: const Duration(milliseconds: 800),
                child: _buildModernHourlyChart(),
              ),
              const SizedBox(height: 24),

              // Status Card with enhanced animations
              FadeInRight(
                delay: const Duration(milliseconds: 400),
                duration: const Duration(milliseconds: 800),
                child: _buildModernStatus(),
              ),
              const SizedBox(height: 24),

              // Refresh Button with rotation
              FadeInUp(
                delay: const Duration(milliseconds: 600),
                duration: const Duration(milliseconds: 800),
                child: _buildModernRefreshButton(),
              ),
              const SizedBox(height: 32),

              // News Section with stagger animations
              FadeInUp(
                delay: const Duration(milliseconds: 800),
                duration: const Duration(milliseconds: 1000),
                child: _buildModernNewsSection(),
              ),
              const SizedBox(height: 24),

              // Test Button with wave effect
              ElasticIn(
                delay: const Duration(milliseconds: 1000),
                duration: const Duration(milliseconds: 1200),
                child: _buildModernTestButton(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FuturisticBottomNav(
        currentIndex: 0,
        onTap: (index) {
          // Navigation handled in the widget
        },
      ),
    );
  }

  Widget _buildModernHeader() {
    return Pulse(
      infinite: false,
      duration: const Duration(milliseconds: 2000),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.9),
              Colors.blue.shade50.withValues(alpha: 0.7),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0066CC).withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.8),
              blurRadius: 10,
              offset: const Offset(-4, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Animated water drop icon
            AnimatedBuilder(
              animation: _waveAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, -2 * _waveAnimation.value),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withValues(alpha: 0.2 + (_waveAnimation.value * 0.1)),
                          blurRadius: 8 + (_waveAnimation.value * 4),
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.water_drop,
                      color: Colors.blue.shade600,
                      size: 24,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AquaArogya Dashboard',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (_isLoadingLocation)
                    Row(
                      children: [
                        AnimatedBuilder(
                          animation: _rotateAnimation,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: _rotateAnimation.value * 3.14,
                              child: SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.blue.shade600,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Fetching location...',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blueGrey.shade600,
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentAddress,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.blueGrey.shade700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _coordinates,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blueGrey.shade500,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _isLoadingLocation ? Colors.grey.shade300 : Colors.blue.shade100,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: _isLoadingLocation ? null : _fetchCurrentLocation,
                icon: AnimatedBuilder(
                  animation: _rotateAnimation,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _isLoadingLocation ? _rotateAnimation.value * 6.28 : 0,
                      child: Icon(
                        Icons.my_location,
                        color: _isLoadingLocation ? Colors.grey : Colors.blue.shade600,
                        size: 20,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernHourlyChart() {
    final hours = [2, 4, 6, 8, 10, 12, 14];
    final status = ['Risky', 'Moderate', 'Good', 'Risky', 'Moderate', 'Good', 'Risky'];
    final statusColors = [
      Colors.red,
      Colors.orange,
      Colors.green,
      Colors.red,
      Colors.orange,
      Colors.green,
      Colors.red,
    ];

    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.98 + (_bounceAnimation.value * 0.02),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [
                  Colors.white,
                  Colors.blue.shade50,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.1 + (_bounceAnimation.value * 0.05)),
                  blurRadius: 15 + (_bounceAnimation.value * 5),
                  offset: Offset(0, 4 + (_bounceAnimation.value * 2)),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AnimatedBuilder(
                      animation: _waveAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, -1 * _waveAnimation.value),
                          child: Icon(Icons.analytics, color: Colors.blue.shade600, size: 20),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Hourly Water Quality',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey.shade800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  height: 280,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withValues(alpha: 0.1 + (_bounceAnimation.value * 0.05)),
                        blurRadius: 8 + (_bounceAnimation.value * 4),
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Status labels with improved design
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: status.asMap().entries.map((entry) {
                            final index = entry.key;
                            final statusText = entry.value;
                            return AnimatedContainer(
                              duration: Duration(milliseconds: 400 + (index * 100)),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColors[index].withValues(alpha: 0.1 + (_bounceAnimation.value * 0.05)),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: statusColors[index].withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                children: [
                                  AnimatedBuilder(
                                    animation: _waveAnimation,
                                    builder: (context, child) {
                                      return Transform.scale(
                                        scale: 0.8 + (_waveAnimation.value * 0.4),
                                        child: Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: statusColors[index],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    statusText,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: statusColors[index],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Enhanced Chart bars with Anime.js-style animations
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: hours.asMap().entries.map((entry) {
                            final index = entry.key;
                            final hour = entry.value;
                            final isSelected = hour == _selectedHour;
                            final barHeight = [40.0, 80.0, 140.0, 60.0, 100.0, 130.0, 50.0][index];

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedHour = hour;
                                });
                              },
                              child: AnimatedBuilder(
                                animation: _bounceAnimation,
                                builder: (context, child) {
                                  final delay = index * 0.1;
                                  final animatedValue = _bounceAnimation.value;
                                  final barScale = animatedValue > delay
                                      ? (animatedValue - delay) / (1 - delay)
                                      : 0.0;

                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 400),
                                    curve: Curves.easeOutBack,
                                    child: Column(
                                      children: [
                                        Transform.scale(
                                          scaleY: barScale,
                                          alignment: Alignment.bottomCenter,
                                          child: Container(
                                            width: isSelected ? 30 : 25,
                                            height: barHeight,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  statusColors[index].withValues(alpha: isSelected ? 0.9 : 0.7),
                                                  statusColors[index].withValues(alpha: isSelected ? 0.7 : 0.5),
                                                ],
                                              ),
                                              borderRadius: BorderRadius.circular(6),
                                              boxShadow: isSelected
                                                  ? [
                                                BoxShadow(
                                                  color: statusColors[index].withValues(alpha: 0.4),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 6),
                                                ),
                                              ]
                                                  : null,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 300),
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: isSelected ? statusColors[index] : Colors.transparent,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '$hour:00',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                              color: isSelected ? Colors.white : Colors.blueGrey.shade600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernStatus() {
    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.98 + (_bounceAnimation.value * 0.02),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.green.shade50,
                  Colors.lightGreen.shade50,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.2 + (_bounceAnimation.value * 0.1)),
                  blurRadius: 10 + (_bounceAnimation.value * 5),
                  offset: Offset(0, 4 + (_bounceAnimation.value * 2)),
                ),
              ],
            ),
            child: Row(
              children: [
                AnimatedBuilder(
                  animation: _waveAnimation,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _waveAnimation.value * 0.1,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withValues(alpha: 0.3 + (_waveAnimation.value * 0.1)),
                              blurRadius: 6 + (_waveAnimation.value * 4),
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.check_circle,
                          color: Colors.green.shade600,
                          size: 24,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Water Quality: EXCELLENT',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'The water quality in your area is currently excellent and safe for consumption. All parameters are within optimal range.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.green.shade700,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernRefreshButton() {
    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.95 + (_bounceAnimation.value * 0.05),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.1 + (_bounceAnimation.value * 0.05)),
                  blurRadius: 8 + (_bounceAnimation.value * 4),
                  offset: Offset(0, 2 + (_bounceAnimation.value * 1)),
                ),
              ],
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _rotateAnimation,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _rotateAnimation.value * 3.14,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.refresh,
                          size: 16,
                          color: Colors.blue.shade600,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 12),
                Text(
                  'Last updated: Just now',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernNewsSection() {
    final newsItems = [
      'Warning: Bell water in Lakhtman, Assam due to flood contamination.',
      'Alert: Avoid well water in Sungkornan Village, Mokokchang.',
      'Update: Water supply restored in Tamenglong; boil for 2 days.',
      'Announcement: Free medical camp at Dinhu Civil Hospital for stomach illnesses.',
      'Urgent: Stop using Dizinya River water in Chumoukedima immediately.',
      'Notice: Water quality safe again in Juwal; boil notice lifted.',
    ];

    final newsColors = [
      Colors.red.shade50,
      Colors.orange.shade50,
      Colors.blue.shade50,
      Colors.green.shade50,
      Colors.red.shade50,
      Colors.green.shade50,
    ];

    final newsIcons = [
      Icons.warning,
      Icons.notification_important,
      Icons.update,
      Icons.campaign,
      Icons.error,
      Icons.verified,
    ];

    return AnimatedBuilder(
      animation: _staggerAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.98 + (_staggerAnimation.value * 0.02),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Colors.blue.shade50,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.1 + (_staggerAnimation.value * 0.05)),
                  blurRadius: 15 + (_staggerAnimation.value * 5),
                  offset: Offset(0, 4 + (_staggerAnimation.value * 2)),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AnimatedBuilder(
                      animation: _waveAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, -1 * _waveAnimation.value),
                          child: Icon(Icons.newspaper, color: Colors.blue.shade600, size: 20),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Water Quality Alerts',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey.shade800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedBuilder(
                      animation: _bounceAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: 0.8 + (_bounceAnimation.value * 0.4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.blue.shade400, Colors.blue.shade600],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${newsItems.length}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...newsItems.asMap().entries.map((entry) {
                  final index = entry.key;
                  final news = entry.value;
                  final delay = index * 0.15;
                  final itemAnimation = _staggerAnimation.value > delay
                      ? (_staggerAnimation.value - delay) / (1 - delay)
                      : 0.0;

                  return Opacity(
                    opacity: itemAnimation,
                    child: Transform.translate(
                      offset: Offset(20 * (1 - itemAnimation), 0),
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 400 + (index * 100)),
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: newsColors[index],
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05 + (itemAnimation * 0.05)),
                              blurRadius: 6 + (itemAnimation * 4),
                              offset: Offset(0, 2 + (itemAnimation * 2)),
                            ),
                          ],
                          border: Border.all(color: newsColors[index].withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedBuilder(
                              animation: _waveAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: 0.8 + (_waveAnimation.value * 0.4),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.1 + (_waveAnimation.value * 0.05)),
                                          blurRadius: 3 + (_waveAnimation.value * 2),
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      newsIcons[index],
                                      color: _getNewsDotColor(index),
                                      size: 16,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${index + 1}. $news',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.blueGrey.shade800,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '2 hours ago',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blueGrey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernTestButton() {
    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.95 + (_bounceAnimation.value * 0.05),
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, '/symptoms');
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              height: 140,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.blue.shade400,
                    Colors.lightBlue.shade600,
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.3 + (_bounceAnimation.value * 0.1)),
                    blurRadius: 15 + (_bounceAnimation.value * 5),
                    offset: Offset(0, 6 + (_bounceAnimation.value * 2)),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Background Pattern with wave animation
                  Positioned(
                    right: 20,
                    top: 20,
                    child: AnimatedBuilder(
                      animation: _waveAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, -5 * _waveAnimation.value),
                          child: Opacity(
                            opacity: 0.1 + (_waveAnimation.value * 0.05),
                            child: const Icon(
                              Icons.water_drop,
                              size: 80,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Content
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          AnimatedBuilder(
                            animation: _waveAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: 0.9 + (_waveAnimation.value * 0.2),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2 + (_waveAnimation.value * 0.1)),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Health Check',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Start symptom analysis',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedBuilder(
                            animation: _waveAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(2 * _waveAnimation.value, 0),
                                child: const Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              );
                            },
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
      },
    );
  }

  Color _getNewsDotColor(int index) {
    switch (index) {
      case 0:
      case 4:
        return Colors.red;
      case 1:
        return Colors.orange;
      case 2:
      case 3:
        return Colors.blue;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
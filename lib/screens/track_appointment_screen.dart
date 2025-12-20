// screens/track_appointment_screen.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../widgets/futuristic_bottom_nav.dart';

class TrackAppointmentScreen extends StatefulWidget {
  const TrackAppointmentScreen({super.key});

  @override
  State<TrackAppointmentScreen> createState() => _TrackAppointmentScreenState();
}

class _TrackAppointmentScreenState extends State<TrackAppointmentScreen> {
  final List<Map<String, dynamic>> _appointments = [
    {
      'id': 'APT001',
      'date': DateTime.now().add(const Duration(days: 2)),
      'time': '10:00 AM',
      'location': 'Dinhu Civil Hospital',
      'status': 'confirmed', // confirmed, pending, completed, cancelled
      'doctor': 'Dr. Sharma',
      'type': 'Medical Camp'
    },
    {
      'id': 'APT002',
      'date': DateTime.now().add(const Duration(days: 5)),
      'time': '2:30 PM',
      'location': 'Lakhtman Health Center',
      'status': 'pending',
      'doctor': 'Dr. Patel',
      'type': 'Follow-up'
    },
    {
      'id': 'APT003',
      'date': DateTime.now().subtract(const Duration(days: 3)),
      'time': '11:15 AM',
      'location': 'Sungkornan Village Camp',
      'status': 'completed',
      'doctor': 'Dr. Gupta',
      'type': 'Medical Camp'
    },
  ];

  String _selectedFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final filteredAppointments = _appointments.where((apt) {
      if (_selectedFilter == 'all') return true;
      return apt['status'] == _selectedFilter;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFE),
      appBar: AppBar(
        title: const Text('Track Appointments'),
        backgroundColor: const Color(0xFF0066CC),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Card
          _buildStatsCard(),
          const SizedBox(height: 16),

          // Appointments List
          Expanded(
            child: filteredAppointments.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredAppointments.length,
              itemBuilder: (context, index) {
                return FadeInUp(
                  delay: Duration(milliseconds: index * 200),
                  child: _buildAppointmentCard(filteredAppointments[index]),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: FuturisticBottomNav(
        currentIndex: 3,
        onTap: (index) {
          // Navigation handled in the widget
        },
      ),
    );
  }

  Widget _buildStatsCard() {
    final confirmedCount = _appointments.where((apt) => apt['status'] == 'confirmed').length;
    final pendingCount = _appointments.where((apt) => apt['status'] == 'pending').length;
    final completedCount = _appointments.where((apt) => apt['status'] == 'completed').length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade50,
            Colors.lightBlue.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Confirmed', confirmedCount, Colors.green),
          _buildStatItem('Pending', pendingCount, Colors.orange),
          _buildStatItem('Completed', completedCount, Colors.blue),
        ],
      ),
    );
  }

  Widget _buildStatItem(String title, int count, Color color) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.blueGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment) {
    final status = appointment['status'];
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case 'confirmed':
        statusColor = Colors.green;
        statusText = 'Confirmed';
        statusIcon = Icons.check_circle;
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusText = 'Pending';
        statusIcon = Icons.pending;
        break;
      case 'completed':
        statusColor = Colors.blue;
        statusText = 'Completed';
        statusIcon = Icons.verified;
        break;
      default:
        statusColor = Colors.grey;
        statusText = 'Cancelled';
        statusIcon = Icons.cancel;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: statusColor.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Appointment #${appointment['id']}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(statusIcon, size: 14, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDetailRow('Date',
              '${appointment['date'].day}/${appointment['date'].month}/${appointment['date'].year}'),
          _buildDetailRow('Time', appointment['time']),
          _buildDetailRow('Location', appointment['location']),
          _buildDetailRow('Doctor', appointment['doctor']),
          _buildDetailRow('Type', appointment['type']),
          const SizedBox(height: 12),
          if (status == 'confirmed')
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _rescheduleAppointment(appointment),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Reschedule'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _cancelAppointment(appointment),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          if (status == 'completed')
            ElevatedButton(
              onPressed: () => _viewReport(appointment),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('View Medical Report'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.blueGrey,
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_today,
            size: 80,
            color: Colors.blueGrey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No Appointments Found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You don\'t have any ${_selectedFilter == 'all' ? '' : _selectedFilter} appointments',
            style: TextStyle(
              color: Colors.blueGrey.shade500,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/appointment');
            },
            child: const Text('Book New Appointment'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Appointments'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildFilterOption('All Appointments', 'all'),
            _buildFilterOption('Confirmed', 'confirmed'),
            _buildFilterOption('Pending', 'pending'),
            _buildFilterOption('Completed', 'completed'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOption(String text, String value) {
    return ListTile(
      leading: Radio<String>(
        value: value,
        groupValue: _selectedFilter,
        onChanged: (newValue) {
          setState(() {
            _selectedFilter = newValue!;
          });
          Navigator.pop(context);
        },
      ),
      title: Text(text),
      onTap: () {
        setState(() {
          _selectedFilter = value;
        });
        Navigator.pop(context);
      },
    );
  }

  void _rescheduleAppointment(Map<String, dynamic> appointment) {
    // Navigate to reschedule screen
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reschedule Appointment'),
        content: const Text('This feature will be available soon.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _cancelAppointment(Map<String, dynamic> appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Appointment'),
        content: const Text('Are you sure you want to cancel this appointment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                appointment['status'] = 'cancelled';
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Appointment cancelled successfully'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  void _viewReport(Map<String, dynamic> appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Medical Report'),
        content: const Text('Medical report will be available here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
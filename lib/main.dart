// lib/main.dart
import 'package:flutter/material.dart';
import 'package:newapp/screens/alert_screen.dart';
import 'package:newapp/screens/track_appointment_screen.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/auth_service.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/signin_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/symptom_reporting_screen.dart';
import 'screens/camp_appointment_screen.dart';
import 'screens/confirmation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // Firebase initialization failed - app can still run without it
    debugPrint('Firebase initialization error: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AuthService(),
      child: MaterialApp(
        title: 'AquaArogya - Water for Wellness',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/welcome': (context) => const WelcomeScreen(),
          '/signin': (context) => const SignInScreen(),
          '/signup': (context) => const SignUpScreen(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/symptoms': (context) => const SymptomReportingScreen(),
          '/appointment': (context) => const CampAppointmentScreen(),
          '/confirmation': (context) => const ConfirmationScreen(),
          '/track-appointment': (context) => const TrackAppointmentScreen(),
          '/alerts': (context) => const AlertScreen(),
        },
      ),
    );
  }
}
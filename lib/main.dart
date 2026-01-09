// lib/main.dart (Updated with Background Tracking)

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import 'core/services/auth/presentation/login_screen.dart';
import 'firebase_options.dart';
// 1. IMPORT YOUR NEW SERVICE
import 'core/services/step_tracker_service.dart';

void main() async {
  // 1. Initialize Widgets
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 3. START BACKGROUND TRACKING
  // This starts the Pedometer stream and local sqflite storage immediately
  StepTrackerService().startTracking();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Cleaner UI
      title: 'FlexiFit',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      // 4. Listen to Auth State Changes
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Show a loading circle while checking state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // If user data exists (user is logged in)
          if (snapshot.hasData) {
            return HomeScreen();
          }

          // If no user data (user is logged out)
          return const LoginScreen();
        },
      ),
    );
  }
}

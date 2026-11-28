import 'package:flutter/material.dart';

import 'screens/auth/welcome_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/onboarding_screen2.dart';
import 'screens/auth/onboarding_screen3.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CoDeal',

      theme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: Colors.green,
        ),
      ),

      home: const WelcomeScreen(),

      routes: {
        '/onboarding': (context) =>
            const OnboardingScreen(),

        '/onboarding2': (context) =>
            const OnboardingScreen2(),

        '/onboarding3': (context) =>
            const OnboardingScreen3(),
      },
    );
  }
}
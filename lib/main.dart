import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';

import 'bloc/auth/auth_cubit.dart';

import 'screens/auth/auth_gate.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/onboarding_screen2.dart';
import 'screens/auth/onboarding_screen3.dart';

// Application initialization
Future<bool> initMyApp() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  return true;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initMyApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [BlocProvider(create: (_) => AuthCubit())],

      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CoDeal',

        theme: ThemeData(
          useMaterial3: true,

          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF145C46)),

          scaffoldBackgroundColor: const Color(0xFFF4F6F3),

          fontFamily: GoogleFonts.inter().fontFamily,
        ),

        home: const AuthGate(),

        routes: {
          '/onboarding': (context) => const OnboardingScreen(),

          '/onboarding2': (context) => const OnboardingScreen2(),

          '/onboarding3': (context) => const OnboardingScreen3(),
        },
      ),
    );
  }
}

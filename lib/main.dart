import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:codeal/features/auth/logic/auth_cubit.dart';

import 'package:codeal/features/saved_promotions/data/saved_promotion_repository.dart';
import 'package:codeal/features/saved_promotions/logic/saved_promotions_cubit.dart';

import 'package:codeal/core/config/firebase_options.dart';
import 'package:codeal/core/router/app_router.dart';
import 'package:codeal/core/services/notification_service.dart';
import 'package:codeal/features/auth/presentation/screens/auth_gate.dart';

Future<void> initMyApp() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  try {
    await NotificationService.instance.init();
  } catch (error) {
    debugPrint('Push notifications are unavailable: $error');
  }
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
      providers: [
        // Existing authentication Cubit
        BlocProvider(create: (_) => AuthCubit()),

        // SQLite Saved Promotions Cubit
        BlocProvider(
          create: (_) => SavedPromotionsCubit(SavedPromotionRepository()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        // Lets long pages scroll by dragging with a mouse or trackpad too
        // (Chrome, desktop, emulator), not only with touch.
        scrollBehavior: const AppScrollBehavior(),
        title: 'CoDeal',
        scaffoldMessengerKey: NotificationService.instance.messengerKey,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF145C46)),
          scaffoldBackgroundColor: const Color(0xFFF4F6F3),
          fontFamily: GoogleFonts.inter().fontFamily,
        ),
        home: const AuthGate(),
        routes: AppRoutes.routes,
      ),
    );
  }
}

/// Default Flutter scrolling ignores mouse drags; this adds them.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.unknown,
  };
}

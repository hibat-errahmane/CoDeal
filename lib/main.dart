import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:codeal/bloc/locale/locale_cubit.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';
import 'package:codeal/features/notifications/data/repositories/notification_repository.dart';
import 'package:codeal/features/notifications/logic/notifications_cubit.dart';

import 'package:codeal/features/saved_promotions/data/saved_promotion_repository.dart';
import 'package:codeal/features/saved_promotions/logic/saved_promotions_cubit.dart';

import 'package:codeal/core/config/firebase_options.dart';
import 'package:codeal/core/router/app_router.dart';
import 'package:codeal/core/services/notification_service.dart';
import 'package:codeal/features/auth/presentation/screens/auth_gate.dart';
import 'package:codeal/l10n/l10n.dart';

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
        BlocProvider(
          create: (_) => AuthCubit(
            beforeSignOut: NotificationService.instance.unregisterCurrentUser,
          ),
        ),
        BlocProvider(
          create: (_) => NotificationsCubit(
            NotificationRepository(),
            onArrival: NotificationService.instance.showArrival,
          ),
        ),
        BlocProvider(create: (_) => LocaleCubit()),
        BlocProvider(
          create: (_) => SavedPromotionsCubit(SavedPromotionRepository()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          // Starts the notification listener for the signed-in user and
          // stops it on sign-out.
          BlocListener<AuthCubit, AuthState>(
            listener: (context, state) {
              final notifications = context.read<NotificationsCubit>();
              if (state is AuthSuccess) {
                notifications.start(state.user);
                NotificationService.instance.openPendingTap();
              } else if (state is AuthSignedOut) {
                notifications.stop();
              }
            },
          ),
          // Push notifications are written in the app's language.
          BlocListener<LocaleCubit, Locale>(
            listener: (context, locale) =>
                NotificationService.instance.setPushLocale(locale.languageCode),
          ),
        ],
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'CoDeal',
              scaffoldMessengerKey: NotificationService.instance.messengerKey,
              navigatorKey: NotificationService.instance.navigatorKey,
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF145C46),
                ),
                scaffoldBackgroundColor: const Color(0xFFF4F6F3),
                fontFamily: GoogleFonts.inter().fontFamily,
              ),
              home: const AuthGate(),
              routes: AppRoutes.routes,
            );
          },
        ),
      ),
    );
  }
}

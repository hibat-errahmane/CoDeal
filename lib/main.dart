import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'bloc/auth/auth_cubit.dart';
import 'features/buying_groups/repositories/buying_group_repository.dart';
import 'features/buying_groups/repositories/dummy_buying_group_repository.dart';
import 'features/buying_groups/repositories/dummy_seller_promotion_repository.dart';
import 'features/buying_groups/repositories/seller_promotion_repository.dart';
import 'features/buying_groups/screens/groups/buying_groups_screen.dart';
import 'features/buying_groups/screens/seller/seller_workspace_shell.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/onboarding_screen2.dart';
import 'screens/auth/onboarding_screen3.dart';

const _launchBuyingGroupsDemo = bool.fromEnvironment('BUYING_GROUPS_DEMO');

final _sellerPromotionRepository = DummySellerPromotionRepository();
final _buyingGroupRepository = DummyBuyingGroupRepository(
  promotions: _sellerPromotionRepository,
);

Future<void> initMyApp() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<SellerPromotionRepository>.value(
            value: _sellerPromotionRepository,
          ),
          ChangeNotifierProvider<BuyingGroupRepository>.value(
            value: _buyingGroupRepository,
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CoDeal',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF145C46),
            ),
            scaffoldBackgroundColor: const Color(0xFFF4F6F3),
            fontFamily: GoogleFonts.inter().fontFamily,
          ),
          home: _launchBuyingGroupsDemo
              ? const BuyingGroupsScreen()
              : const AuthGate(),
          routes: {
            '/onboarding': (context) => const OnboardingScreen(),
            '/onboarding2': (context) => const OnboardingScreen2(),
            '/onboarding3': (context) => const OnboardingScreen3(),
            '/buying-groups': (context) => const BuyingGroupsScreen(),
            '/seller-workspace': (context) => const SellerWorkspaceShell(),
          },
        ),
      ),
    );
  }
}

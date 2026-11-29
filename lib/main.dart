import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bloc/auth/auth_cubit.dart';
import 'features/buying_groups/providers/buying_groups_repository_scope.dart';
import 'features/buying_groups/screens/groups/buying_groups_screen.dart';
import 'features/buying_groups/screens/groups/create_buying_group_screen.dart';
import 'features/buying_groups/screens/seller/seller_workspace_shell.dart';
import 'firebase_options.dart';
import 'models/user_model.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/onboarding_screen2.dart';
import 'screens/auth/onboarding_screen3.dart';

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
          '/buying-groups': (context) => const LiveBuyingGroupsRoute(
            child: BuyingGroupsScreen(showBackButton: true),
          ),
          '/buying-groups/create': (context) {
            final promotionId = ModalRoute.of(context)?.settings.arguments;
            return LiveBuyingGroupsRoute(
              useNestedNavigator: false,
              child: CreateBuyingGroupScreen(
                initialPromotionId: promotionId is String ? promotionId : null,
              ),
            );
          },
          '/seller-workspace': (context) => const LiveBuyingGroupsRoute(
            sellerOnly: true,
            child: SellerWorkspaceShell(),
          ),
        },
      ),
    );
  }
}

/// Wraps any buying-group or seller screen with live Firebase repositories.
/// Loads the current user's profile and provides [BuyingGroupsRepositoryScope].
class LiveBuyingGroupsRoute extends StatefulWidget {
  const LiveBuyingGroupsRoute({
    super.key,
    required this.child,
    this.sellerOnly = false,
    this.useNestedNavigator = true,
  });

  final Widget child;
  final bool sellerOnly;
  final bool useNestedNavigator;

  @override
  State<LiveBuyingGroupsRoute> createState() => _LiveBuyingGroupsRouteState();
}

class _LiveBuyingGroupsRouteState extends State<LiveBuyingGroupsRoute> {
  late Future<UserModel> _profile;

  @override
  void initState() {
    super.initState();
    _profile = _loadProfile();
  }

  Future<UserModel> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Sign in before opening buying groups.');
    }

    final document = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    final data = document.data();
    if (!document.exists || data == null) {
      throw StateError('Your account profile could not be loaded.');
    }
    final userData = Map<String, dynamic>.from(data)..['uid'] = user.uid;
    return UserModel.fromMap(userData);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return _buildError(snapshot.error.toString());
        }

        final user = snapshot.requireData;
        if (widget.sellerOnly && !user.isSeller) {
          return _buildError('A seller account is required for this screen.');
        }
        if (widget.useNestedNavigator) {
          return BuyingGroupsRepositoryNavigator(
            user: user,
            child: widget.child,
          );
        }
        return BuyingGroupsRepositoryScope(user: user, child: widget.child);
      },
    );
  }

  Widget _buildError(String message) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Go back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

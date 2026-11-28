
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import 'sign_in_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() =>
      _RoleSelectionScreenState();
}

class _RoleSelectionScreenState
    extends State<RoleSelectionScreen> {

  String selectedRole = 'Customer';

  static const Color lightGreen = Color(0xFFE6F1EB);

  void _continue() {
    // Connect to the registration screen later.
    debugPrint('Selected role: $selectedRole');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Continue as $selectedRole'),
      ),
    );
  }

 void _signIn() {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SignInScreen(
        role: selectedRole,
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // App bar
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 70,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.textDark,
            size: 26,
          ),
        ),
        title: const Text(
          'Join CoDeal',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20, 20, 20, 30,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Main title
              const Text(
                'How will you use CoDeal?',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Choose your role to get started. Both '
                'roles use the same secure sign in.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.textGrey,
                ),
              ),

              const SizedBox(height: 22),

              // Customer card
              _buildRoleCard(
                role: 'Customer',
                icon: Icons.people_outline,
                description:
                    'Discover deals, buy multiple units '
                    'and save with your buying groups.',
              ),

              const SizedBox(height: 14),

              // Seller card
              _buildRoleCard(
                role: 'Seller',
                icon: Icons.storefront_outlined,
                description:
                    'Create promotions, manage your '
                    'store and fulfil group orders.',
              ),

              const SizedBox(height: 22),

              // Continue button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _continue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Continue as $selectedRole',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // Sign-in link
              Center(
                child: TextButton(
                  onPressed: _signIn,
                  child: const Text(
                    'Already have an account? Sign in',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Reusable role selection card
  Widget _buildRoleCard({
    required String role,
    required IconData icon,
    required String description,
  }) {
    final bool isSelected = selectedRole == role;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? lightGreen : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isSelected
                ? AppColors.primary
                : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            setState(() {
              selectedRole = role;
            });
          },
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(
              minHeight: 142,
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                // Role icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : lightGreen,
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 28,
                    color: isSelected
                        ? Colors.white
                        : AppColors.primary,
                  ),
                ),

                const SizedBox(width: 14),

                // Role information
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      Text(
                        role,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.textGrey,
                        ),
                      ),

                      if (isSelected) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Selected',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // Selection indicator
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration:
                                const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

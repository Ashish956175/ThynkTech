import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/core/network/api_service.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _locationController = TextEditingController();
  
  UserRole _selectedRole = UserRole.buyer;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _businessNameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_emailController.text.isEmpty || 
        _passwordController.text.isEmpty || 
        _businessNameController.text.isEmpty || 
        _locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    final repo = ref.read(authRepoProvider);
    final session = await repo.register(
      email: _emailController.text,
      password: _passwordController.text,
      businessName: _businessNameController.text,
      location: _locationController.text,
      role: _selectedRole,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (session != null) {
        ref.read(userProvider.notifier).state = session;
        context.go('/dashboard');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration failed. Email might already exist.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated Gradient Background
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryBlue.withOpacity(0.8),
                      AppTheme.deepNavy,
                      AppTheme.saffronAccent.withOpacity(0.3),
                    ],
                    begin: Alignment(_controller.value * 2 - 1, -1),
                    end: Alignment(1 - _controller.value * 2, 1),
                  ),
                ),
              );
            },
          ),
          
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: GlassBox(
                  opacity: 0.1,
                  borderRadius: 25,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person_add_outlined, size: 60, color: Colors.white),
                        const SizedBox(height: 16),
                        Text(
                          'Join TradePortal',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Join Pune\'s verified industrial ecosystem',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 32),
                        
                        // Role Selection
                        Row(
                          children: [
                            Expanded(
                              child: _RoleCard(
                                title: 'BUYER',
                                icon: Icons.shopping_cart_outlined,
                                isSelected: _selectedRole == UserRole.buyer,
                                onTap: () => setState(() => _selectedRole = UserRole.buyer),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _RoleCard(
                                title: 'SELLER',
                                icon: Icons.storefront_outlined,
                                isSelected: _selectedRole == UserRole.seller,
                                onTap: () => setState(() => _selectedRole = UserRole.seller),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        GlassTextField(
                          controller: _emailController,
                          hintText: 'Email Address',
                          prefixIcon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 16),
                        GlassTextField(
                          controller: _passwordController,
                          hintText: 'Password',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                        ),
                        const SizedBox(height: 16),
                        GlassTextField(
                          controller: _businessNameController,
                          hintText: 'Business/Firm Name',
                          prefixIcon: Icons.business_outlined,
                        ),
                        const SizedBox(height: 16),
                        GlassTextField(
                          controller: _locationController,
                          hintText: 'Location (e.g. Chakan, Bhosari)',
                          prefixIcon: Icons.location_on_outlined,
                        ),
                        
                        const SizedBox(height: 32),
                        if (_isLoading)
                          const CircularProgressIndicator(color: AppTheme.saffronAccent)
                        else
                          GlassButton(
                            text: 'CREATE INDUSTRIAL ACCOUNT',
                            onPressed: _handleRegister,
                          ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already have an account? ", style: TextStyle(color: Colors.white70)),
                            TextButton(
                              onPressed: () => context.go('/login'),
                              child: const Text('Login', style: TextStyle(color: AppTheme.saffronAccent, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.saffronAccent.withOpacity(0.2) : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? AppTheme.saffronAccent : Colors.white10,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.saffronAccent : Colors.white70,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? AppTheme.saffronAccent : Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

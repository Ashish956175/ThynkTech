import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';
import 'package:tradeportal_frontend/shared/widgets/trust_score_gauge.dart';

class OnboardingWizard extends StatefulWidget {
  const OnboardingWizard({super.key});

  @override
  State<OnboardingWizard> createState() => _OnboardingWizardState();
}

class _OnboardingWizardState extends State<OnboardingWizard> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  String? _selectedRole;

  void _nextPage() {
    if (_currentStep < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } else {
      // Finish Onboarding
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.deepNavy, Color(0xFF1E1E2C)],
              ),
            ),
          ),
          
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: GlassBox(
                borderRadius: 30,
                intensity: GlassIntensity.medium,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Progress Indicator
                    Padding(
                      padding: const EdgeInsets.fromLTRB(40, 40, 40, 0),
                      child: Row(
                        children: List.generate(3, (index) => Expanded(
                          child: Container(
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: index <= _currentStep 
                                  ? AppTheme.saffronAccent 
                                  : Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        )),
                      ),
                    ),
                    
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        onPageChanged: (v) => setState(() => _currentStep = v),
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          SingleChildScrollView(
                            child: _RoleSelectionStep(
                              onRoleSelected: (role) {
                                setState(() => _selectedRole = role);
                                _nextPage();
                              },
                            ),
                          ),
                          SingleChildScrollView(
                            child: _BusinessDetailsStep(onComplete: _nextPage),
                          ),
                          SingleChildScrollView(
                            child: _TrustInitializationStep(onComplete: _nextPage),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleSelectionStep extends StatelessWidget {
  final Function(String) onRoleSelected;
  const _RoleSelectionStep({required this.onRoleSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SectionHeader(
            title: 'Welcome to TradePortal',
            subtitle: 'Choose your business role to begin',
          ),
          const SizedBox(height: 60),
          Row(
            children: [
              Expanded(
                child: _RoleCard(
                  title: 'Industrial Buyer',
                  icon: Icons.shopping_basket_outlined,
                  description: 'Source machines & parts from Pune clusters',
                  onTap: () => onRoleSelected('BUYER'),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _RoleCard(
                  title: 'Industrial Seller',
                  icon: Icons.factory_outlined,
                  description: 'Grow your business with verified B2B leads',
                  onTap: () => onRoleSelected('SELLER'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;
  final VoidCallback onTap;

  const _RoleCard({required this.title, required this.icon, required this.description, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: GlassBox(
        borderRadius: 20,
        intensity: GlassIntensity.low,
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              Icon(icon, size: 48, color: AppTheme.saffronAccent),
              const SizedBox(height: 24),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BusinessDetailsStep extends StatelessWidget {
  final VoidCallback onComplete;
  const _BusinessDetailsStep({required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Business Credentials',
            subtitle: 'Establish your credibility in the network',
          ),
          const SizedBox(height: 40),
          const GlassTextField(label: 'Company Name', hintText: 'e.g. Pune Precision Ltd.'),
          const SizedBox(height: 24),
          const GlassTextField(label: 'GST Number', hintText: '27AAAAA0000A1Z5'),
          const SizedBox(height: 24),
          const GlassTextField(label: 'Primary Location', hintText: 'Chakan Industrial Area, Pune'),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: GlassButton(text: 'VERIFY & CONTINUE', onPressed: onComplete),
          ),
        ],
      ),
    );
  }
}

class _TrustInitializationStep extends StatelessWidget {
  final VoidCallback onComplete;
  const _TrustInitializationStep({required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        children: [
          const SectionHeader(
            title: 'Verification Success!',
            subtitle: 'Your business is now part of the trusted network',
          ),
          const SizedBox(height: 60),
          const TrustScoreGauge(score: 65, size: 160),
          const SizedBox(height: 24),
          const Text(
            'Initial Trust Score: Tier 1',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent),
          ),
          const SizedBox(height: 12),
          const Text(
            'Complete your first trade or lock escrow to boost your score to Tier 2.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: GlassButton(text: 'ENTER DASHBOARD', onPressed: onComplete, color: Colors.green),
          ),
        ],
      ),
    );
  }
}

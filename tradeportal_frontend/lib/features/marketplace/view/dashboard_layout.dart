import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/main.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';

class DashboardLayout extends ConsumerStatefulWidget {
  final Widget child;
  const DashboardLayout({super.key, required this.child});

  @override
  ConsumerState<DashboardLayout> createState() => _DashboardLayoutState();
}

class _DashboardLayoutState extends ConsumerState<DashboardLayout> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  int _getSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/marketplace')) return 1;
    if (location.startsWith('/negotiation')) return 2;
    if (location.startsWith('/rfq') || location.startsWith('/tenders')) return 3;
    if (location.startsWith('/orders')) return 4;
    if (location.startsWith('/escrow')) return 5;
    if (location.startsWith('/analytics')) return 6;
    if (location.startsWith('/pricing')) return 7;
    if (location.startsWith('/admin/health')) return 8;
    if (location.startsWith('/admin/users')) return 9;
    if (location.startsWith('/admin/ethical')) return 10;
    if (location.startsWith('/inventory')) return 11;
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final routerState = GoRouterState.of(context);

    if (user == null) {
      // Redirect to login after the frame renders — prevents blank screen after hot restart
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/login');
      });
      return const Scaffold(backgroundColor: Colors.white, body: SizedBox.shrink());
    }

    final int selectedIndex = _getSelectedIndex(context);

    return Scaffold(
      body: Stack(
        children: [
          // Global Chromatic Pulse Background
          if (isDark)
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(_pulseController.value * 0.5 - 0.25, -0.5),
                        radius: 1.5,
                        colors: [
                          AppTheme.neonBlue.withOpacity(0.04 * _pulseController.value),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          
          Row(
            children: [
              // Sidebar
              Container(
                width: 250,
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.indigoDark : Colors.white,
                  border: Border(right: BorderSide(color: (isDark ? Colors.white : Colors.black).withOpacity(0.05))),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.hub_outlined, color: AppTheme.primaryBlue, size: 30),
                        SizedBox(width: 10),
                        Text(
                          'TradePortal',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            _SidebarItem(
                              icon: Icons.dashboard_outlined,
                              label: 'Dashboard',
                              isSelected: selectedIndex == 0,
                              onTap: () => context.go('/dashboard'),
                            ),
                            _SidebarItem(
                              icon: Icons.shopping_cart_outlined,
                              label: 'Marketplace',
                              isSelected: selectedIndex == 1,
                              onTap: () => context.go('/marketplace'),
                            ),
                            _SidebarItem(
                              icon: Icons.chat_bubble_outline,
                              label: 'Negotiations',
                              isSelected: selectedIndex == 2,
                              onTap: () => context.go('/negotiation/sessions'),
                            ),
                            if (user.role == UserRole.buyer)
                              _SidebarItem(
                                icon: Icons.broadcast_on_home_outlined,
                                label: 'RFQ Hub',
                                isSelected: selectedIndex == 3,
                                onTap: () => context.go('/rfq'),
                              ),
                            if (user.role == UserRole.seller)
                              _SidebarItem(
                                icon: Icons.campaign_outlined,
                                label: 'Tenders',
                                isSelected: selectedIndex == 3,
                                onTap: () => context.go('/tenders'),
                              ),
                            _SidebarItem(
                              icon: Icons.account_balance_wallet_outlined,
                              label: 'Orders',
                              isSelected: selectedIndex == 4,
                              onTap: () => context.go('/orders'),
                            ),
                            _SidebarItem(
                              icon: Icons.security_outlined,
                              label: 'Escrow',
                              isSelected: selectedIndex == 5,
                              onTap: () => context.go('/escrow'),
                            ),
                            _SidebarItem(
                              icon: Icons.bar_chart_outlined,
                              label: 'Analytics',
                              isSelected: selectedIndex == 6,
                              onTap: () => context.go('/analytics'),
                            ),
                            if (user.role == UserRole.seller) ...[
                              _SidebarItem(
                                icon: Icons.inventory_2_outlined,
                                label: 'Manage Inventory',
                                isSelected: selectedIndex == 11,
                                onTap: () => context.go('/inventory/add'),
                              ),
                              _SidebarItem(
                                icon: Icons.payments_outlined,
                                label: 'Pricing & Scaling',
                                isSelected: selectedIndex == 7,
                                onTap: () => context.go('/pricing'),
                              ),
                            ],
                            
                            if (user.role == UserRole.admin) ...[
                              const Padding(
                                padding: EdgeInsets.only(left: 32, top: 24, bottom: 8),
                                child: Text('ADMIN CONTROL', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                              ),
                              _SidebarItem(
                                icon: Icons.monitor_heart_outlined,
                                label: 'System Health',
                                isSelected: selectedIndex == 8,
                                onTap: () => context.go('/admin/health'),
                              ),
                              _SidebarItem(
                                icon: Icons.gavel_outlined,
                                label: 'User Governance',
                                isSelected: selectedIndex == 9,
                                onTap: () => context.go('/admin/users'),
                              ),
                              _SidebarItem(
                                icon: Icons.eco_outlined,
                                label: 'Ethical Audit',
                                isSelected: selectedIndex == 10,
                                onTap: () => context.go('/admin/ethical'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const Divider(indent: 20, endIndent: 20),
                    _SidebarItem(
                      icon: Icons.local_shipping_outlined,
                      label: 'Logistics',
                      isSelected: routerState.matchedLocation == '/logistics',
                      onTap: () => context.go('/logistics'),
                    ),
                    _SidebarItem(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      isSelected: false,
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              
              // Main Content Area
              Expanded(
                child: Column(
                  children: [
                    // Navbar
                    Container(
                      height: 70,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.deepNavy : Colors.white,
                        border: Border(bottom: BorderSide(color: (isDark ? Colors.white : Colors.black).withOpacity(0.05))),
                      ),
                      child: Row(
                        children: [
                          const Text(
                            'Pune Region',
                            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
                          ),
                          const Spacer(),
                          // Search Bar Placeholder
                          Container(
                            width: 300,
                            height: 40,
                            decoration: BoxDecoration(
                              color: (isDark ? Colors.white : Colors.black).withOpacity(0.05),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const TextField(
                              decoration: InputDecoration(
                                hintText: 'Search products, sellers...',
                                prefixIcon: Icon(Icons.search, size: 20),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          IconButton(
                            onPressed: () {
                              ref.read(themeProvider.notifier).state = 
                                isDark ? ThemeMode.light : ThemeMode.dark;
                            },
                            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                          ),
                          const SizedBox(width: 10),
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'profile') context.go('/profile');
                              if (value == 'logout') {
                                // Clear session first, THEN navigate — otherwise router guard bounces back
                                ref.read(userProvider.notifier).state = null;
                                context.go('/login');
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'profile',
                                child: Row(
                                  children: [
                                    Icon(Icons.person_outline, size: 20),
                                    SizedBox(width: 10),
                                    Text('My Profile'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'logout',
                                child: Row(
                                  children: [
                                    Icon(Icons.logout, size: 20, color: Colors.redAccent),
                                    SizedBox(width: 10),
                                    Text('Logout', style: TextStyle(color: Colors.redAccent)),
                                  ],
                                ),
                              ),
                            ],
                            child: const CircleAvatar(
                              radius: 18,
                              backgroundColor: AppTheme.primaryBlue,
                              child: Text('A', style: TextStyle(color: Colors.white, fontSize: 14)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Actual Screen Content
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: isDark ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.deepNavy,
                              AppTheme.indigoDark,
                              Color(0xFF0F172A),
                            ],
                            stops: [0.0, 0.5, 1.0],
                          ) : null,
                          color: isDark ? null : AppTheme.backgroundLight,
                        ),
                        child: ClipRRect(
                          child: Stack(
                            children: [
                              // Subtle Chromatic Glow for Advanced Feel
                              if (isDark)
                                Positioned(
                                  top: -100,
                                  right: -100,
                                  child: Container(
                                    width: 400,
                                    height: 400,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          AppTheme.neonBlue.withOpacity(0.05),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              widget.child,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected 
                ? (isDark ? AppTheme.neonBlue.withOpacity(0.15) : AppTheme.primaryBlue.withOpacity(0.1)) 
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected && isDark 
                ? Border.all(color: AppTheme.neonBlue.withOpacity(0.3)) 
                : null,
            boxShadow: isSelected && isDark ? [
              BoxShadow(
                color: AppTheme.neonBlue.withOpacity(0.2),
                blurRadius: 8,
                spreadRadius: -2,
              )
            ] : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? (isDark ? AppTheme.neonBlue : AppTheme.primaryBlue) : Colors.grey,
                size: 22,
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? (isDark ? Colors.white : AppTheme.primaryBlue) : Colors.grey,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

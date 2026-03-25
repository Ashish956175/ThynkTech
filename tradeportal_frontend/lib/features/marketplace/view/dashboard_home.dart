import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/predictive_chart.dart';

class DashboardHome extends ConsumerWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/login');
      });
      return const Scaffold(backgroundColor: Colors.white, body: SizedBox.shrink());
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Advanced Header with Persona Switcher Visual
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'COMMERCIAL COMMAND CENTER',
                        style: TextStyle(
                          color: AppTheme.neonBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SectionHeader(
                        title: 'Welcome back, ${user.email.split('@')[0]}',
                        subtitle: user.role == UserRole.seller 
                          ? 'Operational Overview • Chakan Industrial Cluster'
                          : 'Procurement Intelligence • Talegaon Region',
                      ),
                    ],
                  ),
                ),
                _SubscriptionBadge(tier: user.subscriptionTier),
              ],
            ),
            const SizedBox(height: 40),
            
            // Smart Insights Row
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _AdvancedStatCard(
                    title: user.role == UserRole.seller ? 'Projected Revenue' : 'Procurement Spend',
                    value: user.role == UserRole.seller ? '₹42,50,000' : '₹12,80,000',
                    subtitle: 'AI Forecast: +12% likely next month',
                    icon: Icons.trending_up,
                    color: AppTheme.neonBlue,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _AdvancedStatCard(
                    title: 'System Trust',
                    value: '88%',
                    subtitle: 'Tier 2 Verified',
                    icon: Icons.verified_user_outlined,
                    color: Colors.greenAccent,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Advanced Analytics Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: PredictiveChart(
                  product: user.role == UserRole.seller ? 'Bulk Cotton T-Shirts' : 'Precision CNC Machining',
                  location: 'Tirupur Cluster',
                  marketPrice: user.role == UserRole.seller ? 180 : 4200,
                  suggestedOffer: user.role == UserRole.seller ? 175 : 4100,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  children: [
                    _QuickActionCommand(
                      role: user.role,
                      onAction: (route) => context.go(route),
                    ),
                    const SizedBox(height: 24),
                    _LogisticsMiniTracker(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Secondary Insights
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: _LiveActivityPane(),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _MarketInsightsPane(),
              ),
            ],
          ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionBadge extends StatelessWidget {
  final String tier;
  const _SubscriptionBadge({required this.tier});

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      intensity: GlassIntensity.low,
      borderRadius: 12,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.stars, color: Colors.amber, size: 18),
            const SizedBox(width: 8),
            Text(
              tier,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdvancedStatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _AdvancedStatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      intensity: GlassIntensity.high,
      borderRadius: 20,
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title.toUpperCase(), style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    const SizedBox(height: 8),
                    Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.auto_awesome, size: 14, color: AppTheme.saffronAccent),
                const SizedBox(width: 8),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveActivityPane extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 20,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('LIVE ECOSYSTEM MONITOR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Icon(Icons.radar, size: 16, color: Colors.blueAccent),
              ],
            ),
            const SizedBox(height: 20),
            _ActivityRow(label: 'Precision Lathe RFQ', status: '3 Bids', time: '2m', isPositive: true),
            _ActivityRow(label: 'Talegaon Logistics', status: 'Delayed', time: '15m', isPositive: false),
            _ActivityRow(label: 'Payment Escrow #44', status: 'Secured', time: '1h', isPositive: true),
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final String label;
  final String status;
  final String time;
  final bool isPositive;

  const _ActivityRow({required this.label, required this.status, required this.time, required this.isPositive});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: isPositive ? Colors.green : Colors.orange)),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(status, style: TextStyle(color: isPositive ? Colors.greenAccent : Colors.orangeAccent, fontSize: 11)),
          const SizedBox(width: 12),
          Text(time, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }
}

class _MarketInsightsPane extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassBox(
      intensity: GlassIntensity.medium,
      borderRadius: 20,
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('INDUSTRIAL PRICE INDEX', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 20),
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [AppTheme.neonBlue.withOpacity(0.1), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
              child: const Center(child: Icon(Icons.auto_graph, color: AppTheme.neonBlue, size: 40)),
            ),
            const SizedBox(height: 16),
            const Text('Steel Grade 304: ₹120/kg (Stable)', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCommand extends StatelessWidget {
  final UserRole role;
  final Function(String) onAction;

  const _QuickActionCommand({required this.role, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 20,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('QUICK COMMANDS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 20),
            _CommandButton(
              icon: role == UserRole.seller ? Icons.add_business : Icons.search,
              label: role == UserRole.seller ? 'Add SKU' : 'Find Part',
              onTap: () => onAction(role == UserRole.seller ? '/pricing' : '/marketplace'),
            ),
            const SizedBox(height: 12),
            _CommandButton(
              icon: role == UserRole.seller ? Icons.list_alt : Icons.post_add,
              label: role == UserRole.seller ? 'Active Tenders' : 'Post RFQ',
              onTap: () => onAction(role == UserRole.seller ? '/tenders' : '/rfq'),
            ),
            if (role == UserRole.admin) ...[
              const SizedBox(height: 12),
              _CommandButton(
                icon: Icons.admin_panel_settings_outlined,
                label: 'System Command',
                onTap: () => onAction('/admin/health'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CommandButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CommandButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.neonBlue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.neonBlue.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.neonBlue),
            const SizedBox(width: 16),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _LogisticsMiniTracker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 20,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ACTIVE TRACKING', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(Icons.local_shipping_outlined, size: 18, color: AppTheme.saffronAccent),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TR-2091 (CNC Parts)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      Text('In Transit: Bhosari Hub', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: const LinearProgressIndicator(
                value: 0.65,
                minHeight: 4,
                backgroundColor: Colors.white12,
                color: AppTheme.saffronAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

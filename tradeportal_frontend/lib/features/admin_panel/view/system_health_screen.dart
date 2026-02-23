import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';
import 'package:tradeportal_frontend/features/admin_panel/providers/admin_provider.dart';
import 'package:go_router/go_router.dart';

class SystemCommandCenter extends ConsumerWidget {
  const SystemCommandCenter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(systemHealthProvider);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'System Command Center',
              subtitle: 'Real-time ecosystem health & JVM infrastructure monitoring.',
            ),
            const SizedBox(height: 32),
            
            healthAsync.when(
              data: (health) => Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _HealthGauge(
                        label: 'Memory Usage', 
                        value: health.usedMemory / (health.totalMemory > 0 ? health.totalMemory : 1), 
                        color: AppTheme.neonBlue,
                        info: '${(health.usedMemory / 1024 / 1024).toStringAsFixed(1)} MB',
                      )),
                      const SizedBox(width: 20),
                      Expanded(child: _HealthGauge(
                        label: 'Active Threads', 
                        value: (health.activeThreads / 200).clamp(0, 1), 
                        color: AppTheme.saffronAccent,
                        info: '${health.activeThreads} Threads',
                      )),
                      const SizedBox(width: 20),
                      Expanded(child: _HealthGauge(
                        label: 'DB Status', 
                        value: health.dbConnected ? 1.0 : 0.0, 
                        color: health.dbConnected ? Colors.greenAccent : Colors.redAccent,
                        info: health.dbConnected ? 'CONNECTED' : 'OFFLINE',
                      )),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _SystemLogPane(uptime: health.uptime)),
                      const SizedBox(width: 24),
                      Expanded(child: _GovernanceSummary(
                        pending: health.pendingVerifications,
                        total: health.totalUsers,
                      )),
                    ],
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.neonBlue)),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthGauge extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final String info;

  const _HealthGauge({required this.label, required this.value, required this.color, required this.info});

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      intensity: GlassIntensity.medium,
      borderRadius: 20,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 20),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 8,
                    backgroundColor: color.withOpacity(0.05),
                    color: color,
                  ),
                ),
                Text('${(value * 100).toInt()}%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Text(info, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _SystemLogPane extends StatelessWidget {
  final String uptime;
  const _SystemLogPane({required this.uptime});

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 20,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('LIVE SYSTEM OVER WATCH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text('UPTIME: $uptime', style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 20),
            _LogEntry(time: 'NOW', level: 'DB', msg: 'Production metrics synced successfully'),
            _LogEntry(time: '17:42:01', level: 'INFO', msg: 'Cluster-Bhosari: RFQ volume peak detected'),
            _LogEntry(time: '17:41:55', level: 'SEC', msg: 'Successful Login: admin@tradeportal.com'),
            _LogEntry(time: '17:40:12', level: 'DB', msg: 'Auto-vacuum completed on product_catalog'),
            _LogEntry(time: '17:38:44', level: 'WARN', msg: 'Latency spike detected (402ms)'),
          ],
        ),
      ),
    );
  }
}

class _LogEntry extends StatelessWidget {
  final String time;
  final String level;
  final String msg;

  const _LogEntry({required this.time, required this.level, required this.msg});

  @override
  Widget build(BuildContext context) {
    Color levelColor = level == 'WARN' ? Colors.orange : (level == 'SEC' ? Colors.purpleAccent : AppTheme.neonBlue);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(time, style: const TextStyle(color: Colors.grey, fontSize: 11, fontFeatures: [FontFeature.tabularFigures()])),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: levelColor.withOpacity(0.1), borderRadius: BorderRadius.circular(4), border: Border.all(color: levelColor.withOpacity(0.3))),
            child: Text(level, style: TextStyle(color: levelColor, fontSize: 9, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(msg, style: const TextStyle(fontSize: 12, color: Colors.white70))),
        ],
      ),
    );
  }
}

class _GovernanceSummary extends StatelessWidget {
  final int pending;
  final int total;

  const _GovernanceSummary({required this.pending, required this.total});

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      intensity: GlassIntensity.high,
      borderRadius: 20,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('USER GOVERNANCE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 24),
            _GovStat(label: 'Total Platform Users', count: total, color: AppTheme.neonBlue),
            const SizedBox(height: 16),
            _GovStat(label: 'Pending Verification', count: pending, color: AppTheme.saffronAccent),
            const SizedBox(height: 16),
            _GovStat(label: 'Flagged Accounts', count: 0, color: Colors.redAccent),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: GlassButton(
                text: 'GOVERNANCE PORTAL', 
                onPressed: () => context.go('/admin/users'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GovStat extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final bool isPercentage;

  const _GovStat({required this.label, required this.count, required this.color, this.isPercentage = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(isPercentage ? '$count%' : count.toString(), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}

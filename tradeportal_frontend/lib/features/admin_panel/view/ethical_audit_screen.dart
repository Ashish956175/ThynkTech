import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';

class EthicalAuditScreen extends ConsumerWidget {
  const EthicalAuditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Ethical & ESG Audit',
              subtitle: 'Monitoring the social and environmental impact of industrial trade.',
            ),
            const SizedBox(height: 32),
            
            Row(
              children: [
                Expanded(
                  child: _ImpactCard(
                    title: 'Fair Trade Parity',
                    value: '94%',
                    desc: 'Manufacturer pricing fairness index',
                    icon: Icons.balance_outlined,
                    color: Colors.greenAccent,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _ImpactCard(
                    title: 'Carbon Offset',
                    value: '1.2k Tons',
                    desc: 'Optimized logistics CO2 reduction',
                    icon: Icons.eco_outlined,
                    color: AppTheme.neonBlue,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            const Text('AI Ethical Transparency Report', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            
            GlassBox(
              intensity: GlassIntensity.medium,
              borderRadius: 20,
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Automated Negotiation Audit',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.saffronAccent),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'The AI negotiation engine has been audited for bias against MSMEs. Success probability metrics are balanced across subscription tiers to ensure fair market access.',
                      style: TextStyle(color: Colors.white70, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    _AuditMetric(label: 'Bias Mitigation Index', value: 0.98),
                    _AuditMetric(label: 'Transparency Disclosure Rate', value: 1.0),
                    _AuditMetric(label: 'Human Oversight Intervention', value: 0.05),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            const SectionHeader(title: 'Top Ethical Manufacturers', subtitle: 'Recognizing sustainable leaders in Pune clusters.'),
            const SizedBox(height: 20),
            
            _EthicalManufacturerRow(name: 'Green Precision Works', cluster: 'Chakan', rating: 'GOLD'),
            _EthicalManufacturerRow(name: 'Solar Tools Pvt Ltd', cluster: 'Bhosari', rating: 'GOLD'),
            _EthicalManufacturerRow(name: 'Eco-Mach Tech', cluster: 'Talegaon', rating: 'SILVER'),
          ],
        ),
      ),
    );
  }
}

class _ImpactCard extends StatelessWidget {
  final String title;
  final String value;
  final String desc;
  final IconData icon;
  final Color color;

  const _ImpactCard({required this.title, required this.value, required this.desc, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 16,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 16),
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _AuditMetric extends StatelessWidget {
  final String label;
  final double value;

  const _AuditMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.white60)),
              Text('${(value * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 4,
              backgroundColor: Colors.white12,
              color: Colors.greenAccent,
            ),
          ),
        ],
      ),
    );
  }
}

class _EthicalManufacturerRow extends StatelessWidget {
  final String name;
  final String cluster;
  final String rating;

  const _EthicalManufacturerRow({required this.name, required this.cluster, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassBox(
        borderRadius: 12,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.stars, color: Colors.amber, size: 20),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(cluster, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                child: Text(rating, style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 10)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

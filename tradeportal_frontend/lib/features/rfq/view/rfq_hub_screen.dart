import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tradeportal_frontend/features/rfq/providers/rfq_provider.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';

class RfqHubScreen extends ConsumerWidget {
  const RfqHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rfqsAsync = ref.watch(myRfqsProvider);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: rfqsAsync.when(
          data: (rfqs) {
            final draftCount = rfqs.where((r) => r.status == 'DRAFT').length;
            final activeCount = rfqs.where((r) => r.status == 'OPEN').length;
            final biddingCount = rfqs.length; // Simplified for demo
            final awardedCount = rfqs.where((r) => r.status == 'AWARDED').length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SectionHeader(
                      title: 'RFQ Workspace',
                      subtitle: 'Manage and track your procurement lifecycle.',
                    ),
                    GlassButton(
                      text: 'POST NEW RFQ',
                      onPressed: () => context.push('/rfq/post'),
                      color: AppTheme.saffronAccent,
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                
                // RFQ Status Summary
                Row(
                  children: [
                    _StatusSummaryCard(label: 'Draft', count: draftCount.toString(), color: Colors.grey),
                    const SizedBox(width: 16),
                    _StatusSummaryCard(label: 'Active', count: activeCount.toString(), color: AppTheme.neonBlue),
                    const SizedBox(width: 16),
                    _StatusSummaryCard(label: 'Bids', count: biddingCount.toString(), color: Colors.orangeAccent),
                    const SizedBox(width: 16),
                    _StatusSummaryCard(label: 'Awarded', count: awardedCount.toString(), color: Colors.greenAccent),
                  ],
                ),
                
                const SizedBox(height: 48),
                
                const Text(
                  'ACTIVE PROCUREMENT PIPELINE',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey, letterSpacing: 1.5),
                ),
                const SizedBox(height: 24),
                
                if (rfqs.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(48.0),
                      child: Text('No active RFQs found. Post your first requirement!', style: TextStyle(color: Colors.grey)),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: rfqs.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final rfq = rfqs[index];
                      return _RfqListItem(
                        title: rfq.productName,
                        status: rfq.status,
                        vendorCount: 0, // In real app, fetch bid count
                        bestPrice: '₹${(rfq.targetPrice / 100000).toStringAsFixed(1)}L',
                        progress: rfq.status == 'AWARDED' ? 1.0 : 0.4,
                      );
                    },
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.saffronAccent)),
          error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
        ),
      ),
    );
  }
}

class _StatusSummaryCard extends StatelessWidget {
  final String label;
  final String count;
  final Color color;

  const _StatusSummaryCard({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassBox(
        intensity: GlassIntensity.low,
        borderRadius: 16,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                count,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
              ),
              const SizedBox(height: 4),
              Text(
                label.toUpperCase(),
                style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RfqListItem extends StatelessWidget {
  final String title;
  final String status;
  final int vendorCount;
  final String bestPrice;
  final double progress;

  const _RfqListItem({
    required this.title,
    required this.status,
    required this.vendorCount,
    required this.bestPrice,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      intensity: GlassIntensity.medium,
      borderRadius: 16,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        'Cluster: Pune East • Valid until March 12',
                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: status),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                _MetricItem(icon: Icons.group_outlined, label: 'Vendors', value: vendorCount.toString()),
                const SizedBox(width: 40),
                _MetricItem(icon: Icons.payments_outlined, label: 'L1 Bid', value: bestPrice),
                const Spacer(),
                SizedBox(
                  width: 150,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${(progress * 100).toInt()}% Completion', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 4,
                          backgroundColor: Colors.white12,
                          color: AppTheme.neonBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                IconButton(onPressed: () {}, icon: const Icon(Icons.arrow_forward, size: 20, color: AppTheme.neonBlue)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'AWARDED': color = Colors.greenAccent; break;
      case 'BIDDING': color = Colors.orangeAccent; break;
      case 'ACTIVE': color = AppTheme.neonBlue; break;
      default: color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 9)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ],
    );
  }
}

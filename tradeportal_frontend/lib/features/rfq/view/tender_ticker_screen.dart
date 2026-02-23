import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/features/rfq/providers/rfq_provider.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';

class TenderTickerScreen extends ConsumerWidget {
  const TenderTickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rfqsAsync = ref.watch(openRfqsProvider);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Live Tenders Ticker',
              subtitle: 'Real-time B2B leads from Bhosari, Chakan, and Talegaon clusters.',
            ),
            const SizedBox(height: 32),
            
            // Advanced Filters Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(label: 'All Regions', isSelected: true),
                  _FilterChip(label: 'CNC Machining'),
                  _FilterChip(label: 'Sheet Metal'),
                  _FilterChip(label: 'IoT Integration'),
                  _FilterChip(label: 'Chemical Processing'),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // The Ticker List
            rfqsAsync.when(
              data: (rfqs) {
                if (rfqs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(48.0),
                      child: Text('No active tenders presently. Stay tuned for Pune cluster updates.', style: TextStyle(color: Colors.grey)),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: rfqs.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final rfq = rfqs[index];
                    return _TenderCard(
                      rfqId: rfq.id,
                      title: rfq.productName,
                      location: rfq.location,
                      value: '₹${(rfq.targetPrice / 100000).toStringAsFixed(1)}L',
                      urgency: rfq.deadline != null && rfq.deadline!.isBefore(DateTime.now().add(const Duration(days: 3))) ? 'HIGH' : 'MEDIUM',
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.neonBlue)),
              error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;

  const _FilterChip({required this.label, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: GlassBox(
        intensity: GlassIntensity.low,
        borderRadius: 30,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppTheme.neonBlue : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}

class _TenderCard extends ConsumerWidget {
  final int rfqId;
  final String title;
  final String location;
  final String value;
  final String urgency;

  const _TenderCard({
    required this.rfqId,
    required this.title,
    required this.location,
    required this.value,
    required this.urgency,
  });

  Future<void> _submitBid(BuildContext context, WidgetRef ref) async {
    final user = ref.read(userProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please login to bid')));
      return;
    }

    try {
      await ref.read(rfqRepoProvider).submitBid(rfqId, {
        'amount': double.tryParse(value.replaceAll('₹', '').replaceAll('L', '00000')) ?? 0.0,
        'terms': 'Standard industrial terms',
        'deliveryDays': 15,
        'seller': {'id': user.id},
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bid submitted successfully!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassBox(
      intensity: GlassIntensity.medium,
      borderRadius: 16,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.neonBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.description_outlined, color: AppTheme.neonBlue, size: 24),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$location • Posted recently',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.neonBlue),
                ),
                const SizedBox(height: 4),
                _UrgencyBadge(urgency: urgency),
              ],
            ),
            const SizedBox(width: 20),
            IconButton(
              onPressed: () => _submitBid(context, ref),
              icon: const Icon(Icons.gavel_outlined, color: AppTheme.neonBlue), // Changed to gavel icon for bidding
            ),
          ],
        ),
      ),
    );
  }
}

class _UrgencyBadge extends StatelessWidget {
  final String urgency;
  const _UrgencyBadge({required this.urgency});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (urgency) {
      case 'HIGH':
      case 'CRITICAL':
        color = Colors.redAccent;
        break;
      case 'MEDIUM':
        color = Colors.orangeAccent;
        break;
      default:
        color = Colors.greenAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        urgency,
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';

class SubscriptionTierScreen extends StatelessWidget {
  const SubscriptionTierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Subscription Tiers',
              subtitle: 'Unlock enterprise features and scale your industrial trade',
            ),
            const SizedBox(height: 48),
            Row(
              children: [
                Expanded(
                  child: _PricingCard(
                    tier: 'FREE',
                    price: '₹0',
                    features: [
                      'Standard Marketplace Listing',
                      '5 Buyer Matches / Month',
                      'Basic Trust Score',
                      'Email Support',
                    ],
                    buttonText: 'CURRENT PLAN',
                    isCurrent: true,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _PricingCard(
                    tier: 'PRO',
                    price: '₹2,499',
                    period: '/month',
                    color: AppTheme.neonBlue,
                    features: [
                      'Priority Marketplace Ranking',
                      'Unlimited Matches',
                      'AI Negotiation Assist',
                      'Verified Seller Badge',
                      '24/7 Priority Support',
                    ],
                    buttonText: 'UPGRADE TO PRO',
                    isPopular: true,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _PricingCard(
                    tier: 'ENTERPRISE',
                    price: '₹9,999',
                    period: '/month',
                    color: AppTheme.saffronAccent,
                    features: [
                      'Global RFQ Broadcast',
                      'Bulk Inventory Engine',
                      'Dedicated Account Manager',
                      'Advanced Fraud Analytics',
                      'Logistics API Access',
                    ],
                    buttonText: 'CONTACT SALES',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PricingCard extends StatelessWidget {
  final String tier;
  final String price;
  final String? period;
  final List<String> features;
  final String buttonText;
  final Color? color;
  final bool isPopular;
  final bool isCurrent;

  const _PricingCard({
    required this.tier,
    required this.price,
    this.period,
    required this.features,
    required this.buttonText,
    this.color,
    this.isPopular = false,
    this.isCurrent = false,
  });

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      intensity: isPopular ? GlassIntensity.high : GlassIntensity.medium,
      child: Stack(
        children: [
          if (isPopular)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: const BoxDecoration(
                  color: AppTheme.neonBlue,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(15),
                    bottomLeft: Radius.circular(15),
                  ),
                ),
                child: const Text(
                  'POPULAR',
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tier,
                  style: TextStyle(
                    color: color ?? Colors.white70,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price,
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    if (period != null)
                      Text(
                        period!,
                        style: const TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                  ],
                ),
                const SizedBox(height: 32),
                const Divider(color: Colors.white12),
                const SizedBox(height: 32),
                ...features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: color ?? Colors.green, size: 18),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          f,
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: GlassButton(
                    text: buttonText,
                    onPressed: isCurrent ? null : () {},
                    color: isCurrent ? Colors.grey : color ?? AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

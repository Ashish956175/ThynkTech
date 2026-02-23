import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';

class LiveTradeTicker extends StatefulWidget {
  const LiveTradeTicker({super.key});

  @override
  State<LiveTradeTicker> createState() => _LiveTradeTickerState();
}

class _LiveTradeTickerState extends State<LiveTradeTicker> {
  late ScrollController _scrollController;
  late Timer _timer;
  final List<String> _trades = [
    'Recent Trade: 500kg Stainless Steel (Chakan) - ₹4.2L',
    'Quote Accepted: CNC Spare Parts (Bhosari) - ₹85k',
    'Escrow Locked: Hydraulic Pump Unit (Hadapsar) - ₹1.2L',
    'New Seller Verified: Industrial Gears Ph-II (Pimpri)',
    'Deal Finalized: Precision Lathe G2 (Talwade) - ₹3.15L',
    'Trust Score Updated: Chakan Electronics +2 pts',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScrolling();
    });
  }

  void _startScrolling() {
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_scrollController.hasClients) {
        double maxScroll = _scrollController.position.maxScrollExtent;
        double currentScroll = _scrollController.offset;
        if (currentScroll >= maxScroll) {
          _scrollController.jumpTo(0);
        } else {
          _scrollController.animateTo(
            currentScroll + 1,
            duration: const Duration(milliseconds: 50),
            curve: Curves.linear,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 0,
      intensity: GlassIntensity.low,
      hasBorder: false,
      child: Container(
        height: 40,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.saffronAccent.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'LIVE TRADES',
                style: TextStyle(
                  color: AppTheme.saffronAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(width: 16),
            const VerticalDivider(width: 1, indent: 8, endIndent: 8),
            const SizedBox(width: 16),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 100, // Large number for looping
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 48),
                    child: Center(
                      child: Text(
                        _trades[index % _trades.length],
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

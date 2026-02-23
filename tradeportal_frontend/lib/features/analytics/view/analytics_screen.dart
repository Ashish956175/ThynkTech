import 'package:flutter/material.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ecosystem Analytics',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          
          Row(
            children: [
              Expanded(
                child: GlassBox(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text('Maharashtra Demand Heatmap', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 20),
                        Container(
                          height: 300,
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [Colors.orange.withOpacity(0.5), Colors.transparent],
                              stops: const [0.3, 1.0],
                            ),
                          ),
                          child: const Center(child: Text('Pune (High) | Mumbai (Medium) | Nagpur (Low)', style: TextStyle(color: Colors.white70))),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: GlassBox(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text('Trade Volume (Monthly)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 20),
                        Container(
                          height: 300,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _Bar(height: 100, label: 'Jan'),
                              _Bar(height: 150, label: 'Feb'),
                              _Bar(height: 200, label: 'Mar'),
                              _Bar(height: 180, label: 'Apr'),
                              _Bar(height: 250, label: 'May'),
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
          
          const SizedBox(height: 32),
          
          const Text('Top Performing Categories (Pune)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            crossAxisSpacing: 20,
            physics: const NeverScrollableScrollPhysics(),
            children: const [
              _CategoryCard(label: 'CNC Machines', growth: '+12%'),
              _CategoryCard(label: 'Hydraulic Parts', growth: '+8%'),
              _CategoryCard(label: 'Auto Components', growth: '+15%'),
              _CategoryCard(label: 'IoT Sensors', growth: '+22%'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double height;
  final String label;
  const _Bar({required this.height, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 40,
          height: height,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppTheme.neonBlue, AppTheme.primaryBlue], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String label;
  final String growth;
  const _CategoryCard({required this.label, required this.growth});

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(growth, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

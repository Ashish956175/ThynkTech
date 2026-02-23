import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';

class LogisticsCommandScreen extends ConsumerWidget {
  const LogisticsCommandScreen({super.key});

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
              title: 'Logistics Command',
              subtitle: 'Real-time asset tracking and fulfillment surveillance.',
            ),
            const SizedBox(height: 32),
            
            // Map Visualization Placeholder
            _AdvancedMapVista(),
            
            const SizedBox(height: 32),
            
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _ActiveShipmentsTable(),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _FulfillmentMetrics(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AdvancedMapVista extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassBox(
      intensity: GlassIntensity.high,
      borderRadius: 24,
      child: Container(
        height: 400,
        width: double.infinity,
        child: Stack(
          children: [
            // Simulated Map Background (Abstract Grid/Nodes)
            CustomPaint(
              painter: _MapPainter(),
              size: Size.infinite,
            ),
            
            // Map UI Overlay
            Positioned(
              top: 20,
              right: 20,
              child: GlassBox(
                intensity: GlassIntensity.low,
                borderRadius: 12,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      _MapToolIcon(icon: Icons.add, label: 'Zoom'),
                      const Divider(color: Colors.white10),
                      _MapToolIcon(icon: Icons.remove, label: 'Out'),
                      const Divider(color: Colors.white10),
                      _MapToolIcon(icon: Icons.layers_outlined, label: 'View'),
                    ],
                  ),
                ),
              ),
            ),
            
            // Active Transit Nodes
            _TransitNode(top: 150, left: 200, label: 'Bhosari Hub', isWarning: false),
            _TransitNode(top: 250, left: 450, label: 'Chakan Cluster', isWarning: true),
            _TransitNode(top: 100, left: 600, label: 'Talegaon Ind.', isWarning: false),
            
            // Floating Status Label
            Positioned(
              bottom: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: AppTheme.neonBlue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'SYSTEM OPERATIONAL: 128 Active Hubs',
                      style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.neonBlue.withOpacity(0.1)
      ..strokeWidth = 1;

    // Grid Lines
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }

    // Abstract Connection Path
    final pathPaint = Paint()
      ..color = AppTheme.neonBlue.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(200, 150);
    path.quadraticBezierTo(350, 100, 450, 250);
    path.lineTo(600, 100);
    
    canvas.drawPath(path, pathPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MapToolIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MapToolIcon({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Icon(icon, color: Colors.white70, size: 20),
    );
  }
}

class _TransitNode extends StatelessWidget {
  final double top;
  final double left;
  final String label;
  final bool isWarning;

  const _TransitNode({required this.top, required this.left, required this.label, this.isWarning = false});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: (isWarning ? Colors.orange : AppTheme.neonBlue).withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: (isWarning ? Colors.orange : AppTheme.neonBlue).withOpacity(0.5)),
            ),
            child: Icon(
              Icons.warehouse_outlined,
              size: 16,
              color: isWarning ? Colors.orangeAccent : AppTheme.neonBlue,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _ActiveShipmentsTable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 20,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('LIVE SHIPMENT QUEUE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1.2)),
            const SizedBox(height: 24),
            _ShipmentItem(id: 'TR-1022', asset: 'Industrial Lathe G2', origin: 'Bhosari', dest: 'Chakan', status: 'IN TRANSIT', progress: 0.7),
            const Divider(color: Colors.white10, height: 32),
            _ShipmentItem(id: 'TR-1045', asset: 'Steel Rails (40 Ton)', origin: 'Talegaon', dest: 'Mumbai Port', status: 'LOADING', progress: 0.2),
            const Divider(color: Colors.white10, height: 32),
            _ShipmentItem(id: 'TR-1089', asset: 'Control Panels', origin: 'Hinjewadi', dest: 'Bhosari', status: 'ARRIVING', progress: 0.95),
          ],
        ),
      ),
    );
  }
}

class _ShipmentItem extends StatelessWidget {
  final String id;
  final String asset;
  final String origin;
  final String dest;
  final String status;
  final double progress;

  const _ShipmentItem({
    required this.id,
    required this.asset,
    required this.origin,
    required this.dest,
    required this.status,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.neonBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
              child: Text(id, style: const TextStyle(color: AppTheme.neonBlue, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(asset, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            Text(status, style: TextStyle(color: progress > 0.9 ? Colors.greenAccent : Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$origin → $dest', style: const TextStyle(color: Colors.grey, fontSize: 11)),
            Text('${(progress * 100).toInt()}%', style: const TextStyle(color: Colors.white54, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 3,
            backgroundColor: Colors.white12,
            color: progress > 0.9 ? Colors.greenAccent : AppTheme.neonBlue,
          ),
        ),
      ],
    );
  }
}

class _FulfillmentMetrics extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MetricCard(title: 'On-Time Fulfillment', value: '98.4%', trend: '+0.2%', icon: Icons.timer_outlined, color: Colors.greenAccent),
        const SizedBox(height: 16),
        _MetricCard(title: 'Active Fleet', value: '42 Units', trend: 'Pune Reg.', icon: Icons.local_shipping_outlined, color: AppTheme.neonBlue),
        const SizedBox(height: 16),
        _MetricCard(title: 'System Latency', value: '12ms', trend: 'Ultra Low', icon: Icons.speed, color: Colors.purpleAccent),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String trend;
  final IconData icon;
  final Color color;

  const _MetricCard({required this.title, required this.value, required this.trend, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 20,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Text(trend, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

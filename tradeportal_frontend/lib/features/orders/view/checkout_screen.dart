import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tradeportal_frontend/core/network/api_service.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  final int sessionId;
  const CheckoutScreen({super.key, required this.sessionId});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  bool _loading = true;
  bool _processing = false;
  Map<String, dynamic>? _sessionData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final api = ref.read(apiServiceProvider);
    try {
      final res = await api.get('/negotiation/sessions/${widget.sessionId}');
      if (res.statusCode == 200) {
        setState(() {
          _sessionData = jsonDecode(res.body);
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load session details';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Connection error: $e';
        _loading = false;
      });
    }
  }

  Future<void> _finalizeTransaction() async {
    if (_sessionData == null) return;
    
    setState(() => _processing = true);
    final api = ref.read(apiServiceProvider);
    
    try {
      // 1. Place the order
      final res = await api.post(
        '/orders/place?productId=${_sessionData!['productId']}&quantity=1',
        {},
      );

      if (res.statusCode == 200) {
        // 2. Update session status to ACCEPTED
        await api.patch('/negotiation/sessions/${widget.sessionId}/status?status=ACCEPTED');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transaction Finalized Successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          context.go('/orders');
        }
      } else {
        throw Exception('Failed to place order (HTTP ${res.statusCode})');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Transaction Failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_error != null) return Scaffold(body: Center(child: Text(_error!, style: const TextStyle(color: Colors.red))));

    final price = (_sessionData!['askingPrice'] as num).toDouble();
    final productName = _sessionData!['productName'] ?? 'Product';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Finalize Transaction',
                  subtitle: 'Securely complete your procurement deal',
                ),
                const SizedBox(height: 32),
                
                GlassBox(
                  borderRadius: 24,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        _buildSummaryItem('Product', productName, icon: Icons.precision_manufacturing),
                        const Divider(color: Colors.white10, height: 40),
                        _buildSummaryItem('Negotiated Price', '₹${price.toStringAsFixed(0)}', isHighlight: true),
                        _buildSummaryItem('Cluster Location', 'Bhosari, Pune', icon: Icons.location_on),
                        _buildSummaryItem('MoQ Status', 'Verified', icon: Icons.verified),
                        
                        const SizedBox(height: 48),
                        
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: _processing ? null : _finalizeTransaction,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.neonBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 8,
                              shadowColor: AppTheme.neonBlue.withOpacity(0.5),
                            ),
                            child: _processing 
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('FINALIZE TRANSACTION', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 16)),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.lock_outline, size: 14, color: Colors.white54),
                            SizedBox(width: 8),
                            Text('Secured by TradePortal Escrow Intelligence', style: TextStyle(color: Colors.white54, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, {IconData? icon, bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (icon != null) ...[Icon(icon, size: 18, color: Colors.white54), const SizedBox(width: 10)],
              Text(label, style: const TextStyle(color: Colors.white70)),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isHighlight ? 24 : 16,
              color: isHighlight ? AppTheme.saffronAccent : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

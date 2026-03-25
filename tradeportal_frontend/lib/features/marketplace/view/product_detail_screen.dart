import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tradeportal_frontend/core/network/api_service.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';
import 'package:tradeportal_frontend/shared/widgets/trust_score_gauge.dart';
import 'package:tradeportal_frontend/features/marketplace/providers/marketplace_provider.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _quantity = 1;
  bool _showAiStrategy = false;
  bool _isNegotiating = false;

  Widget _buildProductImage(String imageUrl) {
    final isLocal = !imageUrl.startsWith('http');
    if (isLocal) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.white.withOpacity(0.05),
          child: const Icon(Icons.precision_manufacturing_outlined, size: 100, color: Colors.grey),
        ),
      );
    }
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: Colors.white.withOpacity(0.05),
        child: const Icon(Icons.precision_manufacturing_outlined, size: 100, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider(null));

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text('Product Details', style: TextStyle(color: Colors.white)),
      ),
      body: productsAsync.when(
        data: (products) {
          final product = products.firstWhere(
            (p) => p.id == widget.productId,
            orElse: () => products.first, // Fallback for demo
          );

          if (_quantity < product.moq) _quantity = product.moq;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column: Product Imagery and description
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Hero(
                        tag: 'product-${product.id}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: _buildProductImage(product.imageUrl),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Technical Specifications',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      _SpecGrid(name: product.name),
                      const SizedBox(height: 32),
                      const Text(
                        'Description',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        product.description,
                        style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.6),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 40),
                // Right Column: Order Actions and AI Suggestions
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      _OrderCard(
                        product: product,
                        quantity: _quantity,
                        onQuantityChanged: (val) => setState(() => _quantity = val),
                      ),
                      const SizedBox(height: 24),
                      _AiNegotiationHub(
                        product: product,
                        showStrategy: _showAiStrategy,
                        onShowStrategy: () => setState(() => _showAiStrategy = true),
                      ),
                      const SizedBox(height: 24),
                      _ContactManufacturerCard(
                        product: product,
                        quantity: _quantity,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.saffronAccent)),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

class _SpecGrid extends StatelessWidget {
  final String name;
  const _SpecGrid({required this.name});

  @override
  Widget build(BuildContext context) {
    final specs = _getSpecs(name);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 3,
      ),
      itemCount: specs.length,
      itemBuilder: (context, index) {
        final spec = specs.entries.toList()[index];
        return GlassBox(
          borderRadius: 12,
          intensity: GlassIntensity.low,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(spec.key, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 4),
                Text(spec.value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        );
      },
    );
  }

  Map<String, String> _getSpecs(String name) {
    if (name.contains('CNC')) {
      return {
        'Precision': '± 0.005mm',
        'Spindle Speed': '6000 RPM',
        'Bed Length': '1500mm',
        'Tool Turret': '12 Stations',
      };
    } else if (name.contains('Compressor')) {
      return {
        'Capacity': '500 Liters',
        'Pressure': '12 Bar',
        'Power': '7.5 HP (3-Phase)',
        'Noise Level': '65 dB',
      };
    }
    return {
      'Category': 'Industrial Supply',
      'Compliance': 'ISO 9001:2015',
      'Warranty': '1 Year OEM',
      'Origin': 'India (MSE)',
    };
  }
}

class _OrderCard extends StatelessWidget {
  final ProductModel product;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  const _OrderCard({
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
  });

  double _getUnitPrice() {
    if (quantity >= 10) return product.price * 0.90; // 10% off
    if (quantity >= 5) return product.price * 0.95; // 5% off
    return product.price;
  }

  @override
  Widget build(BuildContext context) {
    final unitPrice = _getUnitPrice();
    final isDiscounted = unitPrice < product.price;

    return GlassBox(
      borderRadius: 24,
      intensity: GlassIntensity.medium,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Price per Unit', style: TextStyle(color: Colors.grey)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (isDiscounted)
                      Text(
                        '₹${product.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    Text(
                      '₹${unitPrice.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                    ),
                  ],
                ),
              ],
            ),
            if (isDiscounted)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'BULK SAVINGS APPLIED: ${((1 - unitPrice/product.price)*100).toInt()}% OFF',
                    style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            const SizedBox(height: 24),
            const Text('Select Quantity (Units)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            Row(
              children: [
                _QuantityButton(
                  icon: Icons.remove,
                  onPressed: quantity > product.moq ? () => onQuantityChanged(quantity - 1) : null,
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text('$quantity', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                _QuantityButton(
                  icon: Icons.add,
                  onPressed: () => onQuantityChanged(quantity + 1),
                ),
              ],
            ),
            if (quantity == product.moq)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text('Minimum Order Quantity: ${product.moq}', 
                  style: const TextStyle(color: AppTheme.saffronAccent, fontSize: 11)),
              ),
            const SizedBox(height: 24),
            const Divider(color: Colors.white10),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Value', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(
                  '₹${(unitPrice * quantity).toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: GlassButton(
                text: 'PLACE BUY ORDER',
                onPressed: () {},
                color: AppTheme.neonBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _QuantityButton({required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: onPressed == null ? Colors.grey : Colors.white),
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class _AiNegotiationHub extends StatelessWidget {
  final ProductModel product;
  final bool showStrategy;
  final VoidCallback onShowStrategy;

  const _AiNegotiationHub({
    required this.product,
    required this.showStrategy,
    required this.onShowStrategy,
  });

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 24,
      intensity: GlassIntensity.high,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome, color: AppTheme.saffronAccent, size: 20),
                SizedBox(width: 12),
                Text('AI NEGOTIATION AGENT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              ],
            ),
            const SizedBox(height: 20),
            if (!showStrategy)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onShowStrategy,
                  icon: const Icon(Icons.psychology_outlined),
                  label: const Text('GET NEGOTIATION STRATEGY'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.saffronAccent.withOpacity(0.2),
                    foregroundColor: AppTheme.saffronAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              )
            else ...[
              const _StrategyItem(
                label: 'Suggested Counter',
                value: '₹38,50,000',
                icon: Icons.trending_down,
              ),
              const SizedBox(height: 16),
              const _StrategyItem(
                label: 'Success Probability',
                value: '84%',
                icon: Icons.check_circle_outline,
                color: Colors.green,
              ),
              const SizedBox(height: 20),
              const Text(
                'Strategy: Market analysis for Bhosari cluster indicates a 12% margin for bulk procurement. Recommend counter-offer at 92% of asking price.',
                style: TextStyle(color: Colors.white70, fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StrategyItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  const _StrategyItem({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color ?? Colors.white70),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        const Spacer(),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color ?? Colors.white, fontSize: 15)),
      ],
    );
  }
}

class _ContactManufacturerCard extends ConsumerStatefulWidget {
  final ProductModel product;
  final int quantity;

  const _ContactManufacturerCard({
    required this.product,
    required this.quantity,
  });

  @override
  ConsumerState<_ContactManufacturerCard> createState() =>
      _ContactManufacturerCardState();
}

class _ContactManufacturerCardState
    extends ConsumerState<_ContactManufacturerCard> {
  bool _isNegotiating = false;

  /// Creates (or retrieves) a negotiation session and navigates to live chat.
  Future<void> _startNegotiation() async {
    final user = ref.read(userProvider);
    if (user == null) return;

    setState(() => _isNegotiating = true);
    try {
      final api = ref.read(apiServiceProvider);
      final res = await api.post('/negotiation/sessions', {
        'buyerId': user.id,
        'buyerEmail': user.email,
        'sellerId': widget.product.sellerId ?? 1, // fallback if none
        'sellerEmail': widget.product.sellerEmail ?? 'seller@tradeb2b.com',
        'productId': widget.product.id,
        'productName': widget.product.name,
        'askingPrice': widget.product.price,
      });
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        final sessionId = data['id'] as int;
        context.push('/negotiation/$sessionId');
      } else {
        _showError('Failed to start negotiation. Try again.');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      if (mounted) setState(() => _isNegotiating = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 24,
      intensity: GlassIntensity.low,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primaryBlue,
                  child: Icon(Icons.business, size: 20, color: Colors.white),
                ),
                SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rajesh Kumar',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Bhosari Precision Works',
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                Spacer(),
                TrustScoreGauge(score: 85, size: 40),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _isNegotiating
                      ? const Center(
                          child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppTheme.neonBlue)))
                      : OutlinedButton.icon(
                          onPressed: _startNegotiation,
                          icon: const Icon(Icons.chat_bubble_outline, size: 18),
                          label: const Text('NEGOTIATE'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.neonBlue,
                            side: BorderSide(
                                color: AppTheme.neonBlue.withOpacity(0.5)),
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.phone_outlined, size: 18),
                    label: const Text('CALL'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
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

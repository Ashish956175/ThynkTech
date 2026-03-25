import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';
import 'package:tradeportal_frontend/shared/widgets/trust_score_gauge.dart';
import 'package:tradeportal_frontend/shared/widgets/mini_price_chart.dart';
import 'package:tradeportal_frontend/features/marketplace/providers/marketplace_provider.dart';
import 'package:tradeportal_frontend/features/orders/providers/order_provider.dart';

class MarketplaceScreen extends ConsumerWidget {
  const MarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider(null));

    return Scaffold(
      backgroundColor: Colors.transparent,
      endDrawer: const _FilterDrawer(),
      body: productsAsync.when(
        data: (products) => SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Marketplace',
                subtitle: 'Discover verified industrial supplies in Pune clusters',
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  const Spacer(),
                  Builder(
                    builder: (context) => _FilterChip(
                      label: 'Advanced Filters',
                      icon: Icons.tune_outlined,
                      onTap: () => Scaffold.of(context).openEndDrawer(),
                      isPrimary: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const _FilterChip(label: 'Bhosari', icon: Icons.location_on_outlined),
                  const SizedBox(width: 10),
                  const _FilterChip(label: 'Verified Only', icon: Icons.verified_outlined),
                ],
              ),
              const SizedBox(height: 32),
              
              if (products.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(64),
                    child: Text('No products found in this cluster.', style: TextStyle(color: Colors.white70)),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                    childAspectRatio: 0.58,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ProductCard(
                      id: product.id,
                      name: product.name,
                      price: '₹${product.price.toStringAsFixed(0)}', // Basic formatting
                      location: product.location,
                      imageUrl: product.imageUrl,
                      moq: product.moq,
                      isVerified: product.isVerified,
                    );
                  },
                ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.saffronAccent)),
        error: (err, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              const Text('Backend Connection Failed', style: TextStyle(color: Colors.white)),
              const SizedBox(height: 8),
              Text(err.toString(), style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterDrawer extends StatelessWidget {
  const _FilterDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 400,
      backgroundColor: Colors.transparent,
      child: GlassBox(
        borderRadius: 0,
        intensity: GlassIntensity.high,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              const SectionHeader(title: 'Advanced Filters'),
              const SizedBox(height: 40),
              const Text('Trust Score Range', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              RangeSlider(
                values: const RangeValues(70, 100),
                min: 0,
                max: 100,
                divisions: 10,
                activeColor: AppTheme.saffronAccent,
                labels: const RangeLabels('70', '100'),
                onChanged: (values) {},
              ),
              const SizedBox(height: 32),
              const Text('Location Clusters', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FilterChip(label: 'Bhosari MIDC', icon: Icons.precision_manufacturing_outlined),
                  _FilterChip(label: 'Chakan Ind.', icon: Icons.factory_outlined),
                  _FilterChip(label: 'Hadapsar', icon: Icons.business_outlined),
                  _FilterChip(label: 'Pimpri', icon: Icons.settings_input_component_outlined),
                ],
              ),
              const SizedBox(height: 32),
              const Text('Minimum Order Quantity', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const _FilterChip(label: 'Under 10 Units', icon: Icons.shopping_bag_outlined),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: GlassButton(
                  text: 'APPLY FILTERS',
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Reset All', style: TextStyle(color: Colors.grey)),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class ProductCard extends ConsumerStatefulWidget {
  final int id;
  final String name;
  final String price;
  final String location;
  final String imageUrl;
  final int moq;
  final bool isVerified;

  const ProductCard({
    super.key,
    required this.id,
    required this.name,
    required this.price,
    required this.location,
    required this.imageUrl,
    this.moq = 1,
    this.isVerified = false,
  });

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard> {
  bool isHovered = false;
  bool isOrdering = false;

  Future<void> _handleOrder() async {
    setState(() => isOrdering = true);
    try {
      final repo = ref.read(orderRepoProvider);
      await repo.placeOrder(widget.id, widget.moq);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text('Order placed successfully for ${widget.name}!'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Failed to place order: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isOrdering = false);
    }
  }

  Widget _buildProductImage(String imageUrl) {
    final isLocal = !imageUrl.startsWith('http');
    if (isLocal) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Icon(Icons.precision_manufacturing_outlined, size: 50, color: Colors.grey),
        ),
      );
    }
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const Center(
        child: Icon(Icons.precision_manufacturing_outlined, size: 50, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: GestureDetector(
        onTap: () => context.push('/marketplace/detail/${widget.id}'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // perspective
            ..rotateX(isHovered ? -0.05 : 0)
            ..rotateY(isHovered ? 0.05 : 0)
            ..translate(0, isHovered ? -8 : 0),
          child: GlassBox(
            borderRadius: 20,
            intensity: isHovered ? GlassIntensity.medium : GlassIntensity.low,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Image
                    Container(
                      height: 160,
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.1),
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Hero(
                              tag: 'product-${widget.id}',
                              child: _buildProductImage(widget.imageUrl),
                            ),
                            if (isHovered)
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.6),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                widget.location.toUpperCase(),
                                style: const TextStyle(
                                  color: AppTheme.saffronAccent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const Spacer(),
                              _DeliveryChip(),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.name,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.price,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.blueAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _InfoPill(label: 'MOQ: ${widget.moq}', icon: Icons.inventory_2_outlined),
                              const SizedBox(width: 8),
                              if (widget.isVerified)
                                const _InfoPill(label: 'VERIFIED', icon: Icons.verified_outlined, color: Colors.green),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: isOrdering 
                              ? const Center(child: CircularProgressIndicator(color: AppTheme.saffronAccent))
                              : GlassButton(
                                  text: 'VIEW DETAILS',
                                  onPressed: () => context.push('/marketplace/detail/${widget.id}'),
                                ),
                          ),
                          const SizedBox(height: 16),
                          const Divider(color: Colors.white10),
                          const SizedBox(height: 8),
                          MiniPriceChart(
                            data: const [100, 105, 102, 110, 108, 115, 112, 120],
                            isUpward: widget.name.contains('CNC') || widget.name.contains('Hydraulic'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: GlassBox(
                    borderRadius: 12,
                    intensity: GlassIntensity.high,
                    hasBorder: false,
                    child: const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: TrustScoreGauge(score: 88, size: 48),
                    ),
                  ),
                ),
                if (widget.isVerified)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _TrendingTag(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? color;

  const _InfoPill({required this.label, required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? Colors.grey).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color ?? Colors.grey),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color ?? Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        '3-5 DAYS',
        style: TextStyle(color: Colors.blue, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _TrendingTag extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.8),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.trending_up, size: 12, color: Colors.white),
          SizedBox(width: 4),
          Text(
            'TRENDING IN PUNE',
            style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isPrimary;

  const _FilterChip({
    required this.label,
    required this.icon,
    this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isPrimary ? AppTheme.saffronAccent.withOpacity(0.1) : Colors.transparent,
          border: Border.all(
            color: isPrimary ? AppTheme.saffronAccent.withOpacity(0.5) : Colors.grey.withOpacity(0.2),
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isPrimary ? AppTheme.saffronAccent : Colors.grey,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isPrimary ? AppTheme.saffronAccent : Colors.grey,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: isPrimary ? AppTheme.saffronAccent : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

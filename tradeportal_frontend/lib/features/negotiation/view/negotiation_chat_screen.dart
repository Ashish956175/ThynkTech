import 'package:flutter/material.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';

class NegotiationChatScreen extends StatelessWidget {
  final String? initialProduct;
  final String? initialPrice;

  const NegotiationChatScreen({
    super.key,
    this.initialProduct,
    this.initialPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Row(
        children: [
          // Chat Area
          Expanded(
            flex: 3,
            child: Column(
              children: [
                _ChatHeader(productName: initialProduct),
                Expanded(child: _ChatList(productName: initialProduct, price: initialPrice)),
                _ChatInput(),
              ],
            ),
          ),
          
          // AI Insights Panel (Right Panel)
          Container(
            width: 350,
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: Colors.white.withOpacity(0.1))),
            ),
            child: _AiInsightsPanel(productName: initialProduct),
          ),
        ],
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  final String? productName;
  const _ChatHeader({this.productName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.1)))),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: AppTheme.saffronAccent, child: Icon(Icons.business, color: Colors.white)),
          SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bhosari Precision Works', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text('Inquiry for: ${productName ?? "Industrial Supply"}', style: TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
          Spacer(),
          const Icon(Icons.more_vert, color: Colors.grey),
        ],
      ),
    );
  }
}

class _ChatList extends StatelessWidget {
  final String? productName;
  final String? price;

  const _ChatList({this.productName, this.price});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (productName != null)
          _ChatMessage(
            text: "Hi, I'm interested in the $productName. I'd like to propose a counter-offer of ₹$price.",
            isMe: true,
          ),
        _ChatMessage(
          text: "Thanks for reaching out! Let me check our cluster inventory for any volume flexibility on this specific machine.",
          isMe: false,
        ),
      ],
    );
  }
}

class _ChatMessage extends StatelessWidget {
  final String text;
  final bool isMe;

  const _ChatMessage({required this.text, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isMe ? AppTheme.primaryBlue.withOpacity(0.8) : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15).copyWith(
            bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(15),
            bottomLeft: isMe ? const Radius.circular(15) : const Radius.circular(0),
          ),
        ),
        child: Text(text, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}

class _ChatInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Expanded(child: GlassTextField(hintText: "Type your offer...", prefixIcon: Icons.currency_rupee)),
          const SizedBox(width: 15),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.send, color: AppTheme.neonBlue),
            style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.05), padding: const EdgeInsets.all(15)),
          ),
        ],
      ),
    );
  }
}

class _AiInsightsPanel extends StatefulWidget {
  final String? productName;
  const _AiInsightsPanel({this.productName});

  @override
  State<_AiInsightsPanel> createState() => _AiInsightsPanelState();
}

class _AiInsightsPanelState extends State<_AiInsightsPanel> {
  bool _isLoading = true;
  double _probability = 0.74;
  String _riskLevel = 'LOW';
  String _suggestedOffer = '₹2,35,000';
  String _rationale = 'Strategic volume discount calculated for Bhosari cluster.';
  int _sellerRisk = 15;

  @override
  void initState() {
    super.initState();
    _fetchInsights();
  }

  Future<void> _fetchInsights() async {
    setState(() => _isLoading = true);
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isLoading = false;
        // In a real app, this would come from:
        // http.get('/api/v1/ai/negotiation/insights?product=CNC&location=Bhosari...')
        _probability = 0.82;
        _riskLevel = 'LOW';
        _suggestedOffer = '₹2,38,000';
        _rationale = 'Based on Bhosari market trends and seller\'s 15 behavioral score.';
        _sellerRisk = 15;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'AI Intelligence',
                    subtitle: 'Strategic negotiation insights',
                  ),
                  const SizedBox(height: 32),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator(color: AppTheme.neonBlue))
                  else ...[
                    _AiConfidenceMeter(probability: _probability),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Deal Risk:', style: TextStyle(color: Colors.grey)),
                        _RiskBadge(level: _riskLevel),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Seller Behavioral Risk:', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        Text('${_sellerRisk}/100', style: TextStyle(color: _sellerRisk > 70 ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text('AI Suggested Offer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    _SuggestedOfferCard(
                      price: _suggestedOffer,
                      rationale: _rationale,
                    ),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          GlassButton(text: 'ACCEPT SELLER PRICE', onPressed: () {}, color: Colors.green),
          const SizedBox(height: 10),
          GlassButton(text: 'SEND AI COUNTER', onPressed: () {}, color: Colors.blue),
        ],
      ),
    );
  }
}

class _AiConfidenceMeter extends StatelessWidget {
  final double probability;

  const _AiConfidenceMeter({required this.probability});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Success Probability', style: TextStyle(color: Colors.grey, fontSize: 13)),
            Text('${(probability * 100).toInt()}%',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: probability,
            minHeight: 8,
            backgroundColor: Colors.white.withOpacity(0.05),
            color: Colors.green,
          ),
        ),
      ],
    );
  }
}

class _RiskBadge extends StatelessWidget {
  final String level;

  const _RiskBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    Color color = Colors.green;
    if (level == 'MEDIUM') color = Colors.orange;
    if (level == 'HIGH') color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        level,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }
}

class _SuggestedOfferCard extends StatelessWidget {
  final String price;
  final String rationale;

  const _SuggestedOfferCard({required this.price, required this.rationale});

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      borderRadius: 15,
      intensity: GlassIntensity.medium,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, color: AppTheme.saffronAccent, size: 16),
                const SizedBox(width: 8),
                Text(price, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.saffronAccent)),
              ],
            ),
            const SizedBox(height: 8),
            Text(rationale, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.neonBlue.withOpacity(0.2),
                  foregroundColor: AppTheme.neonBlue,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('APPLY SUGGESTION', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';

class EscrowPaymentScreen extends StatelessWidget {
  const EscrowPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450,maxHeight: 500),

          child: GlassBox(
            borderRadius: 25,
            opacity: 0.1,
            child: Padding(
              padding: const EdgeInsets.all(40),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.security, size: 60, color: AppTheme.successGreen),
                      const SizedBox(height: 20),
                      const Text(
                        'Secure Escrow Payment',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Funds are held safely by TradePortal until delivery is confirmed.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 40),
                      
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Column(
                          children: [
                            _PaymentRow(label: 'Order Total', value: '₹4,70,000'),
                            Divider(),
                            _PaymentRow(label: 'Escrow Fee (1%)', value: '₹4,700'),
                            Divider(),
                            _PaymentRow(label: 'Payable Now', value: '₹4,74,700', isBold: true),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      GlassButton(
                        text: 'PAY WITH RAZORPAY',
                        onPressed: () {
                          // Trigger Razorpay Flow
                        },
                        color: AppTheme.primaryBlue,
                      ),
                      
                      const SizedBox(height: 20),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_outline, size: 14, color: Colors.grey),
                          SizedBox(width: 8),
                          Text('PCI-DSS Compliant Gateway', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _PaymentRow({required this.label, required this.value, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: TextStyle(color: Colors.grey, fontWeight: isBold ? FontWeight.bold : FontWeight.normal), overflow: TextOverflow.ellipsis)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}

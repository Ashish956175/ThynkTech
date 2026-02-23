import 'package:flutter/material.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';

class RfqPostScreen extends StatefulWidget {
  const RfqPostScreen({super.key});

  @override
  State<RfqPostScreen> createState() => _RfqPostScreenState();
}

class _RfqPostScreenState extends State<RfqPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _specsController = TextEditingController();
  final _qtyController = TextEditingController();
  final _budgetController = TextEditingController();
  String _unit = 'Units';

  @override
  void dispose() {
    _nameController.dispose();
    _specsController.dispose();
    _qtyController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _submitRfq(WidgetRef ref) async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(userProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please login to post RFQ')));
      return;
    }

    try {
      await ref.read(rfqRepoProvider).postRfq({
        'productName': _nameController.text,
        'description': _specsController.text,
        'quantity': int.tryParse(_qtyController.text) ?? 0,
        'unit': _unit,
        'targetPrice': double.tryParse(_budgetController.text) ?? 0.0,
        'location': 'Pune East', // Mock location for now
        'buyer': {'id': user.id},
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('RFQ Broadcasted to Pune Clusters!')),
        );
        context.pop();
        ref.invalidate(myRfqsProvider);
        ref.invalidate(openRfqsProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Consumer(
        builder: (context, ref, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Broadcast RFQ',
                    subtitle: 'Submit custom requirements to verified Pune industrial clusters',
                  ),
                  const SizedBox(height: 40),
                  
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          children: [
                            GlassTextField(
                              label: 'Product/Service Name',
                              hintText: 'e.g. Custom Forged Steel Bolts (Grade 8.8)',
                              controller: _nameController,
                            ),
                            const SizedBox(height: 24),
                            GlassTextField(
                              label: 'Detailed Specifications',
                              hintText: 'Dimensions, tolerances, material type, etc...',
                              controller: _specsController,
                              maxLines: 4,
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassTextField(
                                    label: 'Quantity',
                                    hintText: 'e.g. 5000',
                                    controller: _qtyController,
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 24),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Unit',
                                        style: TextStyle(color: Colors.white70, fontSize: 14),
                                      ),
                                      const SizedBox(height: 8),
                                      GlassBox(
                                        opacity: 0.05,
                                        borderRadius: 15,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<String>(
                                              value: _unit,
                                              isExpanded: true,
                                              dropdownColor: AppTheme.deepNavy,
                                              style: const TextStyle(color: Colors.white),
                                              items: ['Units', 'KG', 'Tonnes', 'Metres']
                                                  .map((e) => DropdownMenuItem(
                                                    value: e,
                                                    child: Text(e),
                                                  ))
                                                  .toList(),
                                              onChanged: (v) {
                                                if (v != null) setState(() => _unit = v);
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 40),
                      Expanded(
                        child: GlassBox(
                          intensity: GlassIntensity.medium,
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Target Budget',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const SizedBox(height: 16),
                                GlassTextField(
                                  hintText: 'Total Budget (₹)',
                                  prefixIcon: Icons.currency_rupee,
                                  controller: _budgetController,
                                  keyboardType: TextInputType.number,
                                ),
                                const SizedBox(height: 24),
                                const Text(
                                  'Submission Deadline',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const SizedBox(height: 16),
                                GlassBox(
                                  opacity: 0.05,
                                  child: ListTile(
                                    leading: const Icon(Icons.calendar_today, color: AppTheme.neonBlue),
                                    title: const Text('27 Feb 2026', style: TextStyle(color: Colors.white)),
                                    onTap: () {},
                                  ),
                                ),
                                const SizedBox(height: 32),
                                const Divider(color: Colors.white12),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  child: GlassButton(
                                    text: 'BROADCAST TENDER',
                                    onPressed: () => _submitRfq(ref),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

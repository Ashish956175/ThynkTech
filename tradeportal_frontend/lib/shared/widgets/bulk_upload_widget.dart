import 'package:flutter/material.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';

class BulkUploadWidget extends StatefulWidget {
  const BulkUploadWidget({super.key});

  @override
  State<BulkUploadWidget> createState() => _BulkUploadWidgetState();
}

class _BulkUploadWidgetState extends State<BulkUploadWidget> {
  bool _isUploading = false;
  double _progress = 0.0;
  String? _statusMessage;

  void _handleUpload() async {
    setState(() {
      _isUploading = true;
      _statusMessage = 'Analyzing CSV structure...';
    });

    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 300));
      setState(() {
        _progress = i / 10;
        if (i == 5) _statusMessage = 'Importing industrial parts (Bhosari Hub)...';
      });
    }

    setState(() {
      _isUploading = false;
      _statusMessage = 'Success! 1,250 items synced with Global Marketplace.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      intensity: GlassIntensity.medium,
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.neonBlue.withOpacity(0.3), width: 2),
                borderRadius: BorderRadius.circular(15),
                color: AppTheme.neonBlue.withOpacity(0.05),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_upload_outlined, size: 64, color: AppTheme.neonBlue),
                  const SizedBox(height: 16),
                  const Text(
                    'Drag & Drop Inventory CSV',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Supports bulk industrial SKUs and logistics metadata',
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            if (_isUploading) ...[
              LinearProgressIndicator(
                value: _progress,
                backgroundColor: Colors.white12,
                color: AppTheme.neonBlue,
              ),
              const SizedBox(height: 16),
              Text(_statusMessage ?? '', style: const TextStyle(color: AppTheme.neonBlue)),
            ] else if (_statusMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_statusMessage!, style: const TextStyle(color: Colors.green))),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              GlassButton(text: 'UPLOAD ANOTHER', onPressed: _handleUpload),
            ] else
              SizedBox(
                width: double.infinity,
                child: GlassButton(text: 'START BULK IMPORT', onPressed: _handleUpload),
              ),
          ],
        ),
      ),
    );
  }
}

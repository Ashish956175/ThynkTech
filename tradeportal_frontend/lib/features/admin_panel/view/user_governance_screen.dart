import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';
import 'package:tradeportal_frontend/features/admin_panel/providers/admin_provider.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';

class UserGovernanceScreen extends ConsumerWidget {
  const UserGovernanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingUsersAsync = ref.watch(pendingUsersProvider);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'User Governance Portal',
              subtitle: 'Verify manufacturing identities & enforce ecosystem ethics.',
            ),
            const SizedBox(height: 32),
            
            pendingUsersAsync.when(
              data: (users) => _UserGovernanceTable(users: users),
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.neonBlue)),
              error: (err, stack) => Center(child: Text('Error loading users: $err')),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserGovernanceTable extends ConsumerWidget {
  final List<AdminUserModel> users;

  const _UserGovernanceTable({required this.users});

  Future<void> _handleAction(BuildContext context, WidgetRef ref, Future<void> action, String successMsg) async {
    try {
      await action;
      // Refresh the list
      ref.invalidate(pendingUsersProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(successMsg), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassBox(
      intensity: GlassIntensity.medium,
      borderRadius: 20,
      child: Container(
        padding: const EdgeInsets.all(24),
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PENDING APPROVALS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 24),
            if (users.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text('No pending verifications at this time.', style: TextStyle(color: Colors.grey)),
              ))
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(AppTheme.neonBlue.withOpacity(0.05)),
                  columns: const [
                    DataColumn(label: Text('Business Name', style: TextStyle(color: Colors.grey))),
                    DataColumn(label: Text('Role', style: TextStyle(color: Colors.grey))),
                    DataColumn(label: Text('Email', style: TextStyle(color: Colors.grey))),
                    DataColumn(label: Text('Trust Score', style: TextStyle(color: Colors.grey))),
                    DataColumn(label: Text('Actions', style: TextStyle(color: Colors.grey))),
                  ],
                  rows: users.map((user) => _buildDataRow(context, ref, user)).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  DataRow _buildDataRow(BuildContext context, WidgetRef ref, AdminUserModel user) {
    final repo = ref.read(adminRepoProvider);
    final String roleStr = user.role == UserRole.seller ? 'SELLER' : 'BUYER';

    return DataRow(
      cells: [
        DataCell(Text(user.businessName ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.bold))),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: (user.role == UserRole.seller ? AppTheme.saffronAccent : AppTheme.neonBlue).withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
            child: Text(roleStr, style: TextStyle(color: user.role == UserRole.seller ? AppTheme.saffronAccent : AppTheme.neonBlue, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ),
        DataCell(Text(user.email, style: const TextStyle(color: Colors.grey, fontSize: 12))),
        DataCell(
          Row(
            children: [
              Icon(Icons.shield, size: 14, color: user.trustScore > 70 ? Colors.greenAccent : Colors.orangeAccent),
              const SizedBox(width: 8),
              Text('${user.trustScore}%', style: TextStyle(fontWeight: FontWeight.bold, color: user.trustScore > 70 ? Colors.greenAccent : Colors.orangeAccent)),
            ],
          ),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: 20),
                onPressed: () => _handleAction(context, ref, repo.verifyUser(user.id, true), 'User verified successfully'),
                tooltip: 'Approve Business',
              ),
              IconButton(
                icon: const Icon(Icons.cancel_outlined, color: Colors.orangeAccent, size: 20),
                onPressed: () => _handleAction(context, ref, repo.verifyUser(user.id, false), 'User verification rejected'),
                tooltip: 'Reject Verification',
              ),
              IconButton(
                icon: const Icon(Icons.block_flipped, color: Colors.redAccent, size: 20),
                onPressed: () => _handleAction(context, ref, repo.blacklistUser(user.id), 'User blacklisted successfully'),
                tooltip: 'Blacklist Account',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

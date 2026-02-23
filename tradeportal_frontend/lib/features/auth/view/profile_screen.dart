import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';
import 'package:tradeportal_frontend/features/auth/providers/profile_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: profileAsync.when(
        data: (profile) => SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'My Profile',
                subtitle: 'Manage your industrial identity and verified documents',
              ),
              const SizedBox(height: 32),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 200,
                    decoration: BoxDecoration(
                      border: Border(right: BorderSide(color: Colors.white.withOpacity(0.05))),
                    ),
                    child: Column(
                      children: [
                        _buildTabItem(0, Icons.person_outline, 'Account Settings'),
                        _buildTabItem(1, Icons.business_outlined, 'Business Docs'),
                        _buildTabItem(2, Icons.location_on_outlined, 'Addresses'),
                      ],
                    ),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    child: GlassBox(
                      borderRadius: 24,
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: SizedBox(
                          height: 600,
                          child: TabBarView(
                            controller: _tabController,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              _AccountSettingsTab(profile: profile),
                              _BusinessDocsTab(profile: profile),
                              _AddressesTab(profile: profile),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.neonBlue)),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    bool isSelected = _tabController.index == index;
    return InkWell(
      onTap: () => setState(() => _tabController.index = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.neonBlue.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppTheme.neonBlue : Colors.grey, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountSettingsTab extends StatelessWidget {
  final UserProfileModel profile;
  const _AccountSettingsTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Personal Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: _ProfileField(label: 'Full Name', value: profile.fullName, icon: Icons.person_outline)),
            const SizedBox(width: 24),
            Expanded(child: _ProfileField(label: 'Email Address', value: profile.email, icon: Icons.email_outlined)),
          ],
        ),
        const SizedBox(height: 24),
        _ProfileField(label: 'Phone Number', value: profile.phoneNumber ?? 'Not Set', icon: Icons.phone_outlined),
        const SizedBox(height: 48),
        const Text('Security', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        GlassButton(text: 'CHANGE PASSWORD', onPressed: () {}),
      ],
    );
  }
}

class _BusinessDocsTab extends ConsumerWidget {
  final UserProfileModel profile;
  const _BusinessDocsTab({required this.profile});

  Future<void> _submitRequest(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(profileRepoProvider).submitForVerification();
      ref.invalidate(profileProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Verification Request Submitted!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isVerifiedAtAll = profile.verificationStatus == 'VERIFIED';
    final bool isPending = profile.verificationStatus == 'PENDING';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Verified Documents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (!isVerifiedAtAll && !isPending)
              GlassButton(
                text: 'SUBMIT FOR VERIFICATION', 
                onPressed: () => _submitRequest(context, ref),
              ),
          ],
        ),
        const SizedBox(height: 24),
        _DocCard(
          label: 'GST NUMBER',
          number: profile.gstNumber ?? 'Not Provided',
          status: profile.verificationStatus,
          icon: Icons.receipt_long_outlined,
        ),
        const SizedBox(height: 24),
        _DocCard(
          label: 'PAN NUMBER',
          number: profile.panNumber ?? 'Not Provided',
          status: profile.verificationStatus,
          icon: Icons.badge_outlined,
        ),
        const SizedBox(height: 24),
        if (isPending)
          const GlassBox(
            borderRadius: 12,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.saffronAccent),
                  SizedBox(width: 16),
                  Expanded(child: Text('Your verification is currently under review by our governance team.', style: TextStyle(fontSize: 12, color: Colors.white70))),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _AddressesTab extends StatelessWidget {
  final UserProfileModel profile;
  const _AddressesTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Saved Addresses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add, size: 18),
              label: const Text('ADD NEW'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _AddressCard(
          title: 'Location / Hub',
          address: profile.location ?? 'No location data set.',
          isDefault: true,
        ),
        const SizedBox(height: 24),
        _AddressCard(
          title: 'Billing Address',
          address: profile.billingAddress ?? 'Not Provided',
          isDefault: false,
        ),
      ],
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ProfileField({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppTheme.neonBlue),
              const SizedBox(width: 12),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
              const Spacer(),
              const Icon(Icons.edit_outlined, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ],
    );
  }
}

class _DocCard extends StatelessWidget {
  final String label;
  final String number;
  final String status;
  final IconData icon;

  const _DocCard({required this.label, required this.number, required this.status, required this.icon});

  @override
  Widget build(BuildContext context) {
    final bool isVerified = status == 'VERIFIED';
    final bool isPending = status == 'PENDING';
    final Color statusColor = isVerified ? Colors.greenAccent : (isPending ? AppTheme.saffronAccent : Colors.grey);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 30, color: statusColor),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 4),
              Text(number, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: statusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                Icon(isVerified ? Icons.verified : (isPending ? Icons.pending_actions : Icons.info_outline), size: 14, color: statusColor),
                const SizedBox(width: 6),
                Text(status, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final String title;
  final String address;
  final bool isDefault;

  const _AddressCard({required this.title, required this.address, required this.isDefault});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.location_on_outlined, color: AppTheme.neonBlue),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    if (isDefault) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: AppTheme.neonBlue.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                        child: const Text('DEFAULT', style: TextStyle(color: AppTheme.neonBlue, fontSize: 9, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(address, style: const TextStyle(color: Colors.grey, height: 1.5)),
              ],
            ),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert, color: Colors.grey)),
        ],
      ),
    );
  }
}

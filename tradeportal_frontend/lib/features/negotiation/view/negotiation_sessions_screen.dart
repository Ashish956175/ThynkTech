import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tradeportal_frontend/core/network/api_service.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';

// ─── Model ────────────────────────────────────────────────────────────────────

class NegotiationSession {
  final int id;
  final int productId;
  final String productName;
  final double askingPrice;
  final int buyerId;
  final String buyerEmail;
  final int sellerId;
  final String sellerEmail;
  final String status;
  final String? lastMessageAt;

  NegotiationSession.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        productId = j['productId'] ?? 0,
        productName = j['productName'] ?? 'Product',
        askingPrice = ((j['askingPrice'] ?? 0) as num).toDouble(),
        buyerId = j['buyerId'] ?? 0,
        buyerEmail = j['buyerEmail'] ?? '',
        sellerId = j['sellerId'] ?? 0,
        sellerEmail = j['sellerEmail'] ?? '',
        status = j['status'] ?? 'OPEN',
        lastMessageAt = j['lastMessageAt'];
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final negotiationSessionsProvider =
    FutureProvider.autoDispose<List<NegotiationSession>>((ref) async {
  final api = ref.read(apiServiceProvider);
  final user = ref.read(userProvider);
  if (user == null) return [];
  final res = await api.get('/negotiation/sessions?userId=${user.id}');
  if (res.statusCode == 200) {
    final list = jsonDecode(res.body) as List;
    return list.map((e) => NegotiationSession.fromJson(e)).toList();
  }
  return [];
});

// ─── Screen ───────────────────────────────────────────────────────────────────

class NegotiationSessionsScreen extends ConsumerWidget {
  const NegotiationSessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final sessionsAsync = ref.watch(negotiationSessionsProvider);
    final isSeller = user?.role == UserRole.seller;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: isSeller ? 'Buyer Negotiations 📩' : 'My Negotiations 🤝',
              subtitle: isSeller
                  ? 'Respond to buyer enquiries on your products'
                  : 'Track your ongoing negotiations with sellers',
            ),
            const SizedBox(height: 28),
            Expanded(
              child: sessionsAsync.when(
                loading: () => const Center(
                    child:
                        CircularProgressIndicator(color: AppTheme.neonBlue)),
                error: (e, _) => Center(
                    child: Text('Error loading sessions: $e',
                        style: const TextStyle(color: Colors.redAccent))),
                data: (sessions) {
                  if (sessions.isEmpty) {
                    return _EmptyInbox(isSeller: isSeller);
                  }
                  return ListView.separated(
                    itemCount: sessions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _SessionCard(
                      session: sessions[i],
                      currentUser: user!,
                      onTap: () => context.go(
                          '/negotiation/${sessions[i].id}',
                          extra: sessions[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Session Card ─────────────────────────────────────────────────────────────

class _SessionCard extends StatelessWidget {
  final NegotiationSession session;
  final UserSession currentUser;
  final VoidCallback onTap;

  const _SessionCard(
      {required this.session, required this.currentUser, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final iAmBuyer = currentUser.id == session.buyerId;
    final otherEmail = iAmBuyer ? session.sellerEmail : session.buyerEmail;
    final statusColor = session.status == 'OPEN'
        ? Colors.green
        : session.status == 'ACCEPTED'
            ? Colors.blue
            : Colors.orange;

    return GestureDetector(
      onTap: onTap,
      child: GlassBox(
        borderRadius: 16,
        intensity: GlassIntensity.low,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: iAmBuyer
                        ? [AppTheme.primaryBlue, AppTheme.neonBlue]
                        : [AppTheme.saffronAccent, Colors.orange],
                  ),
                ),
                child: Icon(
                    iAmBuyer ? Icons.store_outlined : Icons.person_outline,
                    color: Colors.white,
                    size: 24),
              ),
              const SizedBox(width: 16),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.productName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      iAmBuyer ? 'Seller: $otherEmail' : 'Buyer: $otherEmail',
                      style:
                          const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Listed at ₹${session.askingPrice.toStringAsFixed(0)}',
                      style: TextStyle(
                          color: AppTheme.saffronAccent, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Status badge + arrow
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                      border:
                          Border.all(color: statusColor.withOpacity(0.4)),
                    ),
                    child: Text(session.status,
                        style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 8),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyInbox extends StatelessWidget {
  final bool isSeller;
  const _EmptyInbox({required this.isSeller});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSeller ? Icons.inbox_outlined : Icons.handshake_outlined,
            size: 72,
            color: Colors.white.withOpacity(0.2),
          ),
          const SizedBox(height: 20),
          Text(
            isSeller
                ? 'No buyer enquiries yet'
                : 'No negotiations started',
            style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 18,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            isSeller
                ? 'When a buyer clicks "Negotiate" on your product, it will appear here.'
                : 'Go to Marketplace, find a product, and click "Negotiate" to start.',
            style: const TextStyle(color: Colors.grey, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          if (!isSeller) ...[
            const SizedBox(height: 24),
            GlassButton(
              text: 'GO TO MARKETPLACE',
              onPressed: () => context.go('/marketplace'),
              color: AppTheme.primaryBlue,
            ),
          ]
        ],
      ),
    );
  }
}

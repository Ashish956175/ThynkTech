import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/features/auth/view/login_screen.dart';
import 'package:tradeportal_frontend/features/auth/view/register_screen.dart';
import 'package:tradeportal_frontend/features/auth/view/role_selection_screen.dart';
import 'package:tradeportal_frontend/features/auth/view/onboarding_wizard.dart';
import 'package:tradeportal_frontend/features/marketplace/view/dashboard_layout.dart';
import 'package:tradeportal_frontend/features/marketplace/view/dashboard_home.dart';
import 'package:tradeportal_frontend/main.dart';

import 'package:tradeportal_frontend/features/marketplace/view/marketplace_screen.dart';
import 'package:tradeportal_frontend/features/negotiation/view/negotiation_chat_screen.dart';
import 'package:tradeportal_frontend/features/orders/view/order_tracking_screen.dart';
import 'package:tradeportal_frontend/features/orders/view/escrow_payment_screen.dart';
import 'package:tradeportal_frontend/features/analytics/view/analytics_screen.dart';
import 'package:tradeportal_frontend/features/auth/view/subscription_tier_screen.dart';
import 'package:tradeportal_frontend/features/auth/view/profile_screen.dart';
import 'package:tradeportal_frontend/features/rfq/view/rfq_hub_screen.dart';
import 'package:tradeportal_frontend/features/rfq/view/tender_ticker_screen.dart';
import 'package:tradeportal_frontend/features/logistics/view/logistics_command_screen.dart';
import 'package:tradeportal_frontend/features/marketplace/view/product_detail_screen.dart';
import 'package:tradeportal_frontend/features/admin_panel/view/system_health_screen.dart';
import 'package:tradeportal_frontend/features/admin_panel/view/user_governance_screen.dart';
import 'package:tradeportal_frontend/features/admin_panel/view/ethical_audit_screen.dart';
import 'package:tradeportal_frontend/features/marketplace/view/add_product_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/role-selection',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingWizard(),
      ),
      ShellRoute(
        builder: (context, state, child) => DashboardLayout(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardHome(),
          ),
          GoRoute(
            path: '/marketplace',
            builder: (context, state) => const MarketplaceScreen(),
            routes: [
              GoRoute(
                path: 'detail/:id',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return ProductDetailScreen(productId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/negotiation',
            builder: (context, state) {
              final product = state.uri.queryParameters['product'];
              final price = state.uri.queryParameters['price'];
              return NegotiationChatScreen(
                initialProduct: product,
                initialPrice: price,
              );
            },
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrderTrackingScreen(),
          ),
          GoRoute(
            path: '/escrow',
            builder: (context, state) => const EscrowPaymentScreen(),
          ),
          GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/rfq',
            builder: (context, state) => const RfqHubScreen(),
          ),
          GoRoute(
            path: '/tenders',
            builder: (context, state) => const TenderTickerScreen(),
          ),
          GoRoute(
            path: '/logistics',
            builder: (context, state) => const LogisticsCommandScreen(),
          ),
          GoRoute(
            path: '/pricing',
            builder: (context, state) => const SubscriptionTierScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/admin/health',
            builder: (context, state) => const SystemCommandCenter(),
          ),
          GoRoute(
            path: '/admin/users',
            builder: (context, state) => const UserGovernanceScreen(),
          ),
          GoRoute(
            path: '/admin/ethical',
            builder: (context, state) => const EthicalAuditScreen(),
          ),
          GoRoute(
            path: '/inventory/add',
            builder: (context, state) => const AddProductScreen(),
          ),
        ],
      ),
    ],
  );
});

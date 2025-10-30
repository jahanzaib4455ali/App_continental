import 'package:continental/feature/actionable/customerDetailScreen.dart';
import 'package:continental/feature/auth/logIn.dart';
import 'package:continental/feature/auth/signUp.dart';
import 'package:continental/feature/menu/payments/payment_details_screen.dart';
import 'package:continental/feature/menu/payments/payment_list_screen.dart';
import 'package:continental/feature/menu/profileScreen.dart';
import 'package:continental/feature/onBoarding/onboarding_screen.dart';
import 'package:continental/feature/onBoarding/splashScreen.dart';
import 'package:continental/feature/portfolio/addProperty/addPropertyScreen.dart';
import 'package:continental/widget/bottonNavBar.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: <GoRoute>[
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (BuildContext context, GoRouterState state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (BuildContext context, GoRouterState state) {
          return const OnboardingScreen();
        },
      ),

      GoRoute(
        path: '/login',
        name: 'login',
        builder: (BuildContext context, GoRouterState state) {
          return const LoginScreen();
        },
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (BuildContext context, GoRouterState state) {
          return SignUpScreen();
        },
      ),
      GoRoute(
        path: '/bottomnav',
        name: 'bottomnav',
        builder: (BuildContext context, GoRouterState state) {
          return BottomNav();
        },
        routes: [
          GoRoute(
            path: 'details/:itemId', // Path parameter for the item ID
            name: 'details',
            builder: (BuildContext context, GoRouterState state) {
              // Extract the itemId from the route path
              final itemId = state.pathParameters['itemId']!;
              return CustomerDetailsScreen(itemId: itemId);
            },
          ),

          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (BuildContext context, GoRouterState state) {
              return const ProfileScreen();
            },
          ),

          GoRoute(
            path: 'payments',
            name: 'payments',
            builder: (BuildContext context, GoRouterState state) {
              return const PaymentsScreen();
            },
            routes: [
              GoRoute(
                path: 'details/:paymentId', // Path parameter
                name: 'payment-details',
                builder: (BuildContext context, GoRouterState state) {
                  final paymentId = state.pathParameters['paymentId']!;
                  return PaymentDetailsScreen(paymentId: paymentId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/add-property',
            name: 'add-property',
            builder: (BuildContext context, GoRouterState state) {
              return const AddPropertyScreen();
            },
          ),
        ],
      ),
      //  GoRoute(
      //     path: '/profile',
      //     name: 'profile',
      //     builder: (BuildContext context, GoRouterState state) {
      //       return const ProfileScreen();
      //     },
      //   ),
    ],
  );
}

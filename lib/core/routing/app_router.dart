
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/admin/presentation/screens/admin_login_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../services/auth_service.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',

  redirect: (context, state) {
    final isAdmin = AuthService.instance.isAdmin;
    final location = state.matchedLocation;

    final isLoginPage = location == '/admin/login';
    final isDashboardPage = location == '/admin/dashboard';

    // Protect admin dashboard.
    if (isDashboardPage && !isAdmin) {
      return '/admin/login';
    }

    // Redirect an authenticated admin to dashboard.
    if (isLoginPage && isAdmin) {
      return '/admin/dashboard';
    }

    return null;
  },

  routes: [
    // Public Portfolio
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),

    // Admin Login
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),

    // Admin Dashboard
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
  ],
);

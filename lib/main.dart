import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:async';

import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/language_provider.dart';
import 'core/providers/firebase_auth_provider.dart';
import 'core/localization/app_localizations.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/landing_screen.dart';
import 'features/splash/screens/splash_screen.dart';
import 'features/auth/screens/profile_screen.dart';
import 'features/complaints/screens/department_complaints_screen.dart';
import 'features/home/screens/admin_home_screen.dart';
import 'features/home/screens/add_department_screen.dart';
import 'features/home/screens/citizen_home_screen.dart';
import 'features/home/screens/departments_list_screen.dart';
import 'features/home/screens/department_home_screen.dart';
import 'features/home/screens/citizens_list_screen.dart';
import 'features/home/screens/reports_screen.dart';
import 'features/home/screens/department_detail_screen.dart';
import 'features/home/screens/analytics_screen.dart';
import 'features/complaints/screens/new_complaint_screen.dart';
import 'features/home/screens/department_warnings_screen.dart';
import 'features/complaints/screens/manage_categories_screen.dart';
import 'features/complaints/screens/complaint_detail_screen.dart';
import 'features/complaints/screens/all_complaints_screen.dart';
import 'features/complaints/screens/how_to_file_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = GoRouter(
      initialLocation: '/splash',
      refreshListenable: _RouterRefreshNotifier(ref),
      routes: [
        GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
        GoRoute(path: '/', builder: (context, state) => const LandingScreen()),
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
        GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
        GoRoute(
          path: '/citizen-home',
          builder: (context, state) => CitizenHomeScreen(
            key: ValueKey(state.uri.toString()),
            initialFilter: state.uri.queryParameters['filter'],
          ),
        ),
        GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
        GoRoute(path: '/reports', builder: (context, state) => const ReportsScreen()),
        GoRoute(path: '/analytics', builder: (context, state) => const AnalyticsScreen()),
        GoRoute(path: '/new-complaint', builder: (context, state) => const NewComplaintScreen()),
        GoRoute(path: '/how-to-file', builder: (context, state) => const HowToFileScreen()),
        GoRoute(path: '/manage-categories', builder: (context, state) => const ManageCategoriesScreen()),
        GoRoute(path: '/departments-list', builder: (context, state) => const DepartmentsListScreen()),
        GoRoute(path: '/citizens-list', builder: (context, state) => const CitizensListScreen()),
        GoRoute(
          path: '/complaint-detail',
          builder: (context, state) => ComplaintDetailScreen(complaint: state.extra as Map<String, dynamic>),
        ),
        GoRoute(
          path: '/department-detail',
          builder: (context, state) => DepartmentDetailScreen(department: state.extra as Map<String, dynamic>),
        ),
        GoRoute(path: '/admin-home', builder: (context, state) => const AdminHomeScreen()),
        GoRoute(path: '/dept-home', builder: (context, state) => const DepartmentHomeScreen()),
        GoRoute(path: '/all-complaints', builder: (context, state) => const AllComplaintsScreen()),
        GoRoute(path: '/add-dept', builder: (context, state) => const AddDepartmentScreen()),
        GoRoute(path: '/department-warnings', builder: (context, state) => const DepartmentWarningsScreen()),
        GoRoute(path: '/department-complaints', builder: (context, state) => const DepartmentComplaintsScreen()),
      ],
      redirect: (context, state) {
        final authState = ref.read(firebaseAuthProvider);
        final user = authState.user;
        
        final isSplash = state.uri.path == '/splash';
        final isAuthPage = ['/', '/login', '/signup', '/forgot-password'].contains(state.uri.path);

        // While initializing, stay on current page
        if (authState.isLoading && (isSplash || isAuthPage)) return null;

        // If not logged in, force to landing unless already on an auth page or splash
        if (user == null) {
          return (isAuthPage || isSplash) ? null : '/';
        }

        // If logged in and on an auth page (including landing and splash), redirect to correct dashboard based on role
        if (isAuthPage || isSplash) {
          if (user.role == 'admin') return '/admin-home';
          if (user.role == 'department') return '/dept-home';
          return '/citizen-home';
        }

        return null;
      },
    );

    final locale = ref.watch(languageProvider);

    return MaterialApp.router(
      title: 'Citizen Connect',
      theme: AppTheme.greenTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ur')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(WidgetRef ref) {
    ref.listen(firebaseAuthProvider, (_, __) => notifyListeners());
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/home/dashboard_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'config/auth0_config.dart';
import 'models/user_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    // .env file not found, will use default values
    print('Warning: .env file not found. Using default configuration.');
  }
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    
    return MaterialApp(
      title: 'Warehouse Management',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends ConsumerStatefulWidget {
  const AuthWrapper({super.key});

  @override
  ConsumerState<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends ConsumerState<AuthWrapper> {
  static const platform = MethodChannel('com.example.hello_world/auth');

  @override
  void initState() {
    super.initState();
    print('🚀 AuthWrapper initialized');
    _setupMethodChannel();
  }

  void _setupMethodChannel() {
    platform.setMethodCallHandler((MethodCall call) async {
      print('📱 Method channel called: ${call.method}');
      
      if (call.method == 'authCallbackComplete') {
        print('🎉 Auth callback completion signal received from Android');
        // Trigger the special deep link callback handling
        await ref.read(authProvider.notifier).handleDeepLinkCallback();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    
    // 🚀 DEMO MODE - Bypass authentication completely
    if (Auth0Config.demoMode) {
      print('🎯 DEMO MODE ACTIVE - Bypassing authentication!');
      // Create a demo user for the dashboard
      final demoUser = UserModel(
        id: 'demo-user-123',
        email: 'demo@warehouse.app',
        name: 'Demo User',
        role: 'MANAGER', // You can change this role as needed
      );
      
      // Force set demo user in auth state if not already set
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!authState.isAuthenticated || authState.user?.id != 'demo-user-123') {
          ref.read(authProvider.notifier).setDemoUser(demoUser);
        }
      });
      
      return const DashboardScreen();
    }
    
    // Debug logging
    print('Auth State - Loading: ${authState.isLoading}, Authenticated: ${authState.isAuthenticated}, User: ${authState.user?.name}, Error: ${authState.error}');
    
    if (authState.isLoading) {
      print('Showing splash screen - loading');
      return const SplashScreen();
    }
    
    if (authState.isAuthenticated && authState.user != null) {
      print('Showing dashboard - authenticated with user: ${authState.user!.name}');
      return const DashboardScreen();
    }
    
    print('Showing splash screen - not authenticated');
    return const SplashScreen();
  }
}

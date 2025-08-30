import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auth0_flutter/auth0_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../config/auth0_config.dart';
import '../models/user_model.dart';

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final UserModel? user;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    UserModel? user,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      error: error ?? this.error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  late final Auth0 _auth0;

  AuthNotifier() : super(const AuthState()) {
    _initAuth0();
    _checkAuthState();
  }

  void _initAuth0() {
    print('🔧 Initializing Auth0 SDK...');
    print('📋 Domain: "${Auth0Config.domain}"');
    print('📋 Client ID: "${Auth0Config.clientId}"');
    print('📋 Is Configured: ${Auth0Config.isConfigured}');
    
    _auth0 = Auth0(
      Auth0Config.domain,
      Auth0Config.clientId,
    );
    
    print('✅ Auth0 SDK initialized successfully');
  }

  Future<void> _checkAuthState() async {
    print('🔍 Starting enhanced auth state check with SDK 1.12.0...');
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // Use enhanced retry mechanism for better SDK integration
      await checkAuthStateWithRetry(maxRetries: 3);
    } catch (e) {
      print('💥 Error in enhanced auth check: $e');
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        user: null,
        error: e.toString(),
      );
    }
  }

  Future<void> login() async {
    try {
      print('Starting login process...');
      state = state.copyWith(isLoading: true, error: null);

      print('Calling Auth0 webAuthentication with scheme: com.example.hello-world');
      print('Redirect URI: ${Auth0Config.redirectUri}');
      print('Domain: ${Auth0Config.domain}');
      
      final credentials = await _auth0.webAuthentication(
        scheme: 'com.example.hello-world'
      ).login(
        redirectUrl: Auth0Config.redirectUri,
        audience: 'https://${Auth0Config.domain}/api/v2/',
        scopes: {'openid', 'profile', 'email', 'read:users'},
      );

      print('Auth0 login returned credentials: ${credentials.accessToken.isNotEmpty ? "SUCCESS" : "EMPTY"}');
      
      if (credentials.accessToken.isNotEmpty) {
        final userInfo = credentials.user;
        print('User info received: ${userInfo.name}, ${userInfo.email}, ${userInfo.sub}');
        
        final user = UserModel(
          id: userInfo.sub,
          email: userInfo.email ?? '',
          name: userInfo.name ?? '',
          role: _extractRole(userInfo.customClaims),
        );

        print('Created user model: ${user.toString()}');

        // Store credentials locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', credentials.accessToken);
        await prefs.setString('user_data', user.toJsonString());
        
        print('Stored credentials locally, updating state...');

        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: user,
          error: null,
        );
        
        print('Login completed successfully!');
        
        // Trigger enhanced auth check to ensure SDK credentials are processed
        print('🔄 Triggering enhanced auth check after successful login...');
        await Future.delayed(const Duration(seconds: 1)); // Give SDK time to store credentials
        await checkAuthStateWithRetry(maxRetries: 5);
      } else {
        print('ERROR: Empty access token received');
        state = state.copyWith(
          isLoading: false,
          error: 'Authentication failed: Empty access token',
        );
      }
    } catch (e) {
      print('LOGIN ERROR: $e');
      print('ERROR TYPE: ${e.runtimeType}');
      
      // Check if this is a user cancellation (not a real error)
      if (e.toString().contains('User cancelled') || e.toString().contains('cancelled') || e.toString().contains('CANCELLED')) {
        print('User cancelled login - resetting to initial state');
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          user: null,
          error: null, // Don't show error for user cancellation
        );
        return; // Don't rethrow for cancellation
      }
      
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        user: null,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      state = state.copyWith(isLoading: true);

      await _auth0.webAuthentication(
        scheme: 'com.example.hello-world'
      ).logout();

      // Clear local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('access_token');
      await prefs.remove('user_data');

      state = const AuthState();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Public method to manually check auth state (useful after deep link return)
  Future<void> checkAuthState() async {
    print('🔄 Public checkAuthState called');
    await _checkAuthState();
  }

  // Special method to handle deep link callbacks with patience
  Future<void> handleDeepLinkCallback() async {
    print('🔗 Deep link callback received - waiting for SDK to process...');
    
    // Give the Auth0 SDK time to process the deep link internally
    await Future.delayed(const Duration(seconds: 2));
    
    // Clear any previous errors before checking
    if (state.error != null) {
      print('🧹 Clearing previous error state for deep link handling');
      state = state.copyWith(error: null);
    }
    
    // Check auth state with more retries after callback
    print('🔍 Checking auth state after deep link callback...');
    await checkAuthStateWithRetry(maxRetries: 8);
  }

  // Method to clear error state
  void clearError() {
    if (state.error != null) {
      print('🧹 Clearing error state');
      state = state.copyWith(error: null);
    }
  }

  // Method to manually refresh auth state with timeout
  Future<bool> refreshAuthWithTimeout({Duration timeout = const Duration(seconds: 10)}) async {
    print('⏰ Starting auth refresh with ${timeout.inSeconds}s timeout...');
    
    try {
      final result = await Future.any([
        _checkAuthState(),
        Future.delayed(timeout, () => throw TimeoutException('Auth refresh timed out', timeout))
      ]);
      
      print('✅ Auth refresh completed within timeout');
      return state.isAuthenticated;
    } catch (e) {
      print('❌ Auth refresh failed or timed out: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Authentication refresh failed: ${e.toString()}',
      );
      return false;
    }
  }

  // Manual token exchange for Auth0 SDK 1.12.0 when PKCE fails
  Future<void> handleAuthCallbackManual(String code, String stateParam) async {
    print('🔧 Starting manual token exchange with Auth0 SDK 1.12.0...');
    print('📋 Code: ${code.substring(0, 10)}...');
    print('📋 State: ${stateParam.substring(0, 10)}...');
    
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      // Manual token exchange using Auth0 API
      print('🔄 Exchanging code for tokens via Auth0 API...');
      
      final dio = Dio();
      final response = await dio.post(
        'https://${Auth0Config.domain}/oauth/token',
        data: {
          'grant_type': 'authorization_code',
          'client_id': Auth0Config.clientId,
          'code': code,
          'redirect_uri': Auth0Config.redirectUri,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
        ),
      );
      
      if (response.statusCode == 200) {
        final tokenData = response.data;
        final accessToken = tokenData['access_token'] as String;
        
        print('✅ Successfully exchanged code for tokens!');
        print('📝 Access token length: ${accessToken.length}');
        
        // Get user info using the access token
        final userInfoResponse = await dio.get(
          'https://${Auth0Config.domain}/userinfo',
          options: Options(
            headers: {
              'Authorization': 'Bearer $accessToken',
            },
          ),
        );
        
        if (userInfoResponse.statusCode == 200) {
          final userInfo = userInfoResponse.data;
          print('👤 User info: $userInfo');
          
          final user = UserModel(
            id: userInfo['sub'] as String,
            email: userInfo['email'] as String? ?? '',
            name: userInfo['name'] as String? ?? '',
            role: _extractRole(userInfo),
          );
          
          print('👥 Created user model: $user');
          
          // Store credentials locally
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('access_token', accessToken);
          await prefs.setString('user_data', user.toJsonString());
          print('💾 Stored credentials locally');
          
          state = state.copyWith(
            isLoading: false,
            isAuthenticated: true,
            user: user,
            error: null,
          );
          print('🎉 Manual authentication completed successfully!');
        } else {
          throw Exception('Failed to fetch user info: ${userInfoResponse.statusCode}');
        }
      } else {
        throw Exception('Token exchange failed: ${response.statusCode} - ${response.data}');
      }
      
    } catch (e) {
      print('💥 Error in manual token exchange: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Authentication failed: ${e.toString()}',
      );
    }
  }

  // Enhanced auth state check that waits longer for SDK processing
  Future<void> checkAuthStateWithRetry({int maxRetries = 5}) async {
    print('🔄 Enhanced auth state check with retries...');
    
    for (int i = 0; i < maxRetries; i++) {
      try {
        print('🔍 Attempt ${i + 1}/$maxRetries - Checking SDK credentials...');
        final credentials = await _auth0.credentialsManager.credentials();
        
        if (credentials.accessToken.isNotEmpty) {
          print('✅ Found valid credentials on attempt ${i + 1}!');
          final userInfo = credentials.user;
          print('👤 User info: name="${userInfo.name}", email="${userInfo.email}", sub="${userInfo.sub}"');
          
          final user = UserModel(
            id: userInfo.sub,
            email: userInfo.email ?? '',
            name: userInfo.name ?? '',
            role: _extractRoleFromClaims(userInfo.customClaims),
          );

          print('👥 Created user model: $user');

          // Store credentials locally for offline access
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('access_token', credentials.accessToken);
          await prefs.setString('user_data', user.toJsonString());
          print('💾 Stored credentials locally');

          state = state.copyWith(
            isLoading: false,
            isAuthenticated: true,
            user: user,
            error: null,
          );
          print('🎉 Auth state updated - User is authenticated via SDK!');
          return;
        }
      } catch (e) {
        print('❌ Attempt ${i + 1}/$maxRetries failed: $e');
      }
      
      if (i < maxRetries - 1) {
        print('⏳ Waiting 2 seconds before retry...');
        await Future.delayed(const Duration(milliseconds: 2000));
      }
    }
    
    print('😞 All SDK retry attempts failed - checking SharedPreferences fallback...');
    
    // Fallback to SharedPreferences check
    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('access_token');
      final userJson = prefs.getString('user_data');
      
      print('💾 SharedPreferences - Token: ${accessToken != null ? "EXISTS (${accessToken.length} chars)" : "NULL"}');
      print('💾 SharedPreferences - User: ${userJson != null ? "EXISTS" : "NULL"}');
      
      if (accessToken != null && userJson != null) {
        print('✅ Found credentials in SharedPreferences');
        final user = UserModel.fromJsonString(userJson);
        print('👥 Restored user model: $user');
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: user,
          error: null,
        );
        print('🎉 Auth state updated from SharedPreferences - User is authenticated!');
        return;
      }
    } catch (e) {
      print('💥 Error checking SharedPreferences: $e');
    }
    
    // No credentials found anywhere
    print('❌ No credentials found - user not authenticated');
    state = state.copyWith(
      isLoading: false,
      isAuthenticated: false,
      user: null,
      error: null,
    );
  }

  String _extractRole(Map<String, dynamic>? userInfo) {
    if (userInfo == null) return 'PICKER'; // Default role
    
    // Extract role from Auth0 custom claims in userInfo
    // Try different possible claim formats
    final customClaims = userInfo['https://warehouse.app/roles'] as List?;
    if (customClaims != null && customClaims.isNotEmpty) {
      return customClaims.first.toString().toUpperCase();
    }
    
    // Fallback to checking app_metadata or user_metadata
    final appMetadata = userInfo['app_metadata'] as Map<String, dynamic>?;
    if (appMetadata != null && appMetadata['roles'] != null) {
      final roles = appMetadata['roles'] as List?;
      if (roles != null && roles.isNotEmpty) {
        return roles.first.toString().toUpperCase();
      }
    }
    
    return 'PICKER'; // Default role
  }

  String _extractRoleFromClaims(Map<String, dynamic>? customClaims) {
    if (customClaims == null) return 'PICKER'; // Default role
    
    // Extract role from Auth0 SDK custom claims format
    final roles = customClaims['https://warehouse.app/roles'] as List?;
    if (roles != null && roles.isNotEmpty) {
      return roles.first.toString().toUpperCase();
    }
    
    return 'PICKER'; // Default role
  }
  
  // 🚀 DEMO MODE - Set a demo user to bypass authentication
  void setDemoUser(UserModel demoUser) {
    print('🎯 Setting demo user: ${demoUser.name} (${demoUser.role})');
    state = state.copyWith(
      isLoading: false,
      isAuthenticated: true,
      user: demoUser,
      error: null,
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auth0_flutter/auth0_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    _auth0 = Auth0(
      Auth0Config.domain,
      Auth0Config.clientId,
    );
  }

  Future<void> _checkAuthState() async {
    state = state.copyWith(isLoading: true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('access_token');
      final userJson = prefs.getString('user_data');
      
      if (accessToken != null && userJson != null) {
        final user = UserModel.fromJsonString(userJson);
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: user,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> login() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final credentials = await _auth0.webAuthentication(
        scheme: 'com.example.hello-world'
      ).login(
        redirectUrl: Auth0Config.redirectUri,
        audience: 'https://${Auth0Config.domain}/api/v2/',
        scopes: {'openid', 'profile', 'email', 'read:users'},
      );

      if (credentials.accessToken.isNotEmpty) {
        final userInfo = credentials.user;
        final user = UserModel(
          id: userInfo.sub,
          email: userInfo.email ?? '',
          name: userInfo.name ?? '',
          role: _extractRole(userInfo.customClaims),
        );

        // Store credentials locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', credentials.accessToken);
        await prefs.setString('user_data', user.toJsonString());

        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: user,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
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

  String _extractRole(Map<String, dynamic>? customClaims) {
    if (customClaims == null) return 'PICKER'; // Default role
    
    // Extract role from Auth0 custom claims
    // Adjust this based on your Auth0 configuration
    final roles = customClaims['https://warehouse.app/roles'] as List?;
    if (roles != null && roles.isNotEmpty) {
      return roles.first.toString().toUpperCase();
    }
    
    return 'PICKER'; // Default role
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Auth0Config {
  static String get domain => dotenv.env['AUTH0_DOMAIN'] ?? '';
  static String get clientId => dotenv.env['AUTH0_CLIENT_ID'] ?? '';
  static String get redirectUri => 'com.example.hello-world://callback';
  static String get apiBaseUrl => dotenv.env['API_BASE_URL'] ?? 'http:localhost:8080/api';
  static String get appName => dotenv.env['APP_NAME'] ?? 'Warehouse Management';
  
  // 🚀 DEMO MODE - Set this to true to bypass authentication
  static bool get demoMode => dotenv.env['DEMO_MODE']?.toLowerCase() == 'true';
  
  static bool get isConfigured => domain.isNotEmpty && clientId.isNotEmpty;
}
// SCHEME://dev-sbu2qwqfd8j0zwlm.us.auth0.com/android/
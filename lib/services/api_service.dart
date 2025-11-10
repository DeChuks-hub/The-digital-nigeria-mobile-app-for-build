import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../utils/token_manager.dart';

/// Digital Nigeria 2025 - API Service
/// 
/// Handles all HTTP requests to the backend API

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Generic POST method
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}$endpoint'),
            headers: ApiConfig.headers,
            body: jsonEncode(data),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Login with email and password
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.login}'),
            headers: ApiConfig.headers,
            body: jsonEncode({
              'email': email,
              'password': password,
              'remember_me': rememberMe,
            }),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Register new user
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String? tier,
    String? token,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.register}'),
            headers: ApiConfig.headers,
            body: jsonEncode({
              'full_name': fullName,
              'email': email,
              'password': password,
              'tier': tier,
              'registration_token': token,
            }),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // QR Code Login
  Future<Map<String, dynamic>> qrLogin({required String qrCode}) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.qrLogin}'),
            headers: ApiConfig.headers,
            body: jsonEncode({'qr_code': qrCode}),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Validate registration token
  Future<Map<String, dynamic>> validateToken({required String token}) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.validateToken}'),
            headers: ApiConfig.headers,
            body: jsonEncode({'token': token}),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Forgot password
  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    try {
      print('🔐 Attempting forgot password for: $email');
      print('📡 Endpoint: ${ApiConfig.apiBaseUrl}${ApiConfig.forgotPassword}');
      
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.forgotPassword}'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              // Add CORS-related headers for web compatibility
              'Access-Control-Allow-Origin': '*',
            },
            body: jsonEncode({'email': email}),
          )
          .timeout(ApiConfig.timeout);

      print('✅ Forgot password response: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      print('❌ Forgot password error: $e');
      
      // Provide better error messaging for CORS issues
      if (e.toString().contains('Failed to fetch') || 
          e.toString().contains('CORS') ||
          e.toString().contains('ClientException')) {
        return {
          'success': false,
          'message': 'Network error: Unable to connect to the server. This might be a CORS issue on web. Please try using the mobile app or contact support.',
          'error': e.toString(),
        };
      }
      
      return _handleError(e);
    }
  }

  // Get registration tiers
  Future<Map<String, dynamic>> getTiers() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.getTiers}'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get user profile
  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'No authentication token found'};
      }

      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.userProfile}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Update user profile
  Future<Map<String, dynamic>> updateProfile({
    required Map<String, dynamic> data,
  }) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'No authentication token found'};
      }

      final response = await http
          .put(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.updateProfile}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get event information
  Future<Map<String, dynamic>> getEventInfo() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.eventInfo}'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get speakers
  Future<Map<String, dynamic>> getSpeakers() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.speakers}'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Initialize Paystack payment
  Future<Map<String, dynamic>> initializePayment(Map<String, dynamic> paymentData) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}/registration/initialize-payment'),
            headers: ApiConfig.headers,
            body: jsonEncode(paymentData),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Verify Paystack payment
  Future<Map<String, dynamic>> verifyPayment({
    required String reference,
  }) async {
    try {
      final token = await TokenManager.getToken();
      final headers = token != null
          ? ApiConfig.getAuthHeaders(token)
          : ApiConfig.headers;

      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.verifyPayment}'),
            headers: headers,
            body: jsonEncode({'reference': reference}),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // Handle HTTP response
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body);
      
      // Log for debugging
      print('🔍 API Response: $data');
      
      // Return the parsed JSON directly (don't double-wrap in 'data')
      return data as Map<String, dynamic>;
    } else {
      final errorData = jsonDecode(response.body);
      return {
        'success': false,
        'message': errorData['message'] ?? 'An error occurred',
        'errors': errorData['errors'],
        'statusCode': response.statusCode,
      };
    }
  }

  // Handle errors
  Map<String, dynamic> _handleError(dynamic error) {
    print('❌ API Error: $error');
    print('❌ Error Type: ${error.runtimeType}');
    
    String message = 'Network error. Please try again.';
    
    final errorString = error.toString();
    
    if (errorString.contains('TimeoutException')) {
      message = 'Request timeout. Server is not responding.';
    } else if (errorString.contains('SocketException')) {
      message = 'Cannot connect to server. Please check your internet connection.';
    } else if (errorString.contains('Failed to fetch') || errorString.contains('ClientException')) {
      message = 'Cannot reach the server. Please ensure:\n• Internet is connected\n• Server is running\n• CORS is enabled (for web)';
    } else if (errorString.contains('FormatException')) {
      message = 'Server returned invalid data.';
    } else if (errorString.contains('HandshakeException')) {
      message = 'SSL certificate error. Server security issue.';
    }
    
    return {
      'success': false,
      'message': message,
      'error': error.toString(),
      'errorType': error.runtimeType.toString(),
    };
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import '../config/api_config.dart';
import '../utils/token_manager.dart';

/// Digital Nigeria 2025 - Production API Service
/// 
/// Handles all HTTP requests to the real production backend
/// Uses the official Nigeria Energy Summit API endpoints

class ApiServiceV2 {
  static final ApiServiceV2 _instance = ApiServiceV2._internal();
  factory ApiServiceV2() => _instance;
  ApiServiceV2._internal();

  // 🌐 CONNECTIVITY CHECKING
  Future<bool> _checkConnectivity() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      return connectivityResult != ConnectivityResult.none;
    } catch (e) {
      print('⚠️ Connectivity check failed: $e');
      return false;
    }
  }

  /// Test server connectivity
  Future<Map<String, dynamic>> testServerConnectivity() async {
    try {
      final hasConnectivity = await _checkConnectivity();
      if (!hasConnectivity) {
        return {
          'success': false,
          'message': 'No internet connection',
          'errorType': 'ConnectivityError'
        };
      }

      // Try to reach the base API URL
      final response = await http.get(
        Uri.parse(ApiConfig.apiBaseUrl),
        headers: ApiConfig.headers,
      ).timeout(const Duration(seconds: 10));

      return {
        'success': true,
        'message': 'Server is reachable',
        'statusCode': response.statusCode
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Cannot reach server: $e',
        'errorType': 'ServerUnreachable'
      };
    }
  }

  // 🔐 AUTHENTICATION METHODS

  /// QR Code Login (Primary login method)
  /// POST https://btm.nigeriaenergysummit.com/api/v1/admin/login/qr
  /// 
  /// Request Body: { "qr_code": "SCAN_DATA" }
  /// 
  /// Expected Response:
  /// {
  ///   "success": true,
  ///   "message": "Login successful",
  ///   "data": {
  ///     "token": "bearer_token_here",
  ///     "user": {
  ///       "id": 1,
  ///       "full_name": "John Doe",
  ///       "email": "john@example.com",
  ///       "qr_code": "DN2025-XXXXX",
  ///       "tier": "VIP",
  ///       "phone": "+234...",
  ///       "company": "Company Name",
  ///       "job_title": "CEO",
  ///       ...
  ///     }
  ///   }
  /// }
  Future<Map<String, dynamic>> qrLogin({required String qrCode}) async {
    try {
      // Check internet connectivity first
      final hasConnectivity = await _checkConnectivity();
      if (!hasConnectivity) {
        return {
          'success': false,
          'message': 'No internet connection. Please check your network and try again.',
          'errorType': 'ConnectivityError'
        };
      }

      print('🔐 QR Login - Code: $qrCode');
      print('📡 Endpoint: ${ApiConfig.apiBaseUrl}${ApiConfig.qrLogin}');
      
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.qrLogin}'),
            headers: ApiConfig.headers,
            body: jsonEncode({'qr_code': qrCode}),
          )
          .timeout(ApiConfig.timeout);

      print('📬 QR Login Response: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');
      
      final result = _handleResponse(response);
      
      // Handle specific QR login errors
      if (!result['success'] && response.statusCode == 500) {
        final errorMessage = result['message']?.toString() ?? '';
        if (errorMessage.contains('Duplicate entry') && errorMessage.contains('users_email_unique')) {
          return {
            'success': false,
            'message': 'This QR code has already been registered. Please contact support if you need to access your account.',
            'errorType': 'DuplicateUser',
            'statusCode': 500,
          };
        }
      }
      
      return result;
    } catch (e) {
      print('❌ QR Login Error: $e');
      return _handleError(e);
    }
  }

  /// Logout
  /// POST https://btm.nigeriaenergysummit.com/api/v1/admin/logout
  /// 
  /// Requires: Authorization header with Bearer token
  Future<Map<String, dynamic>> logout() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      print('🚪 Logging out...');
      print('📡 Endpoint: ${ApiConfig.apiBaseUrl}${ApiConfig.logout}');
      
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.logout}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      print('📬 Logout Response: ${response.statusCode}');
      
      // Clear local token regardless of response
      await TokenManager.clearToken();
      
      return _handleResponse(response);
    } catch (e) {
      print('❌ Logout Error: $e');
      // Still clear token even if request fails
      await TokenManager.clearToken();
      return _handleError(e);
    }
  }

  // 👤 USER METHODS

  /// Get Authenticated User Details
  /// GET https://btm.nigeriaenergysummit.com/api/user
  /// 
  /// Requires: Authorization header with Bearer token
  /// 
  /// Expected Response:
  /// {
  ///   "success": true,
  ///   "data": {
  ///     "id": 1,
  ///     "full_name": "John Doe",
  ///     "email": "john@example.com",
  ///     "qr_code": "DN2025-XXXXX",
  ///     "tier": "VIP",
  ///     "phone": "+234...",
  ///     ...
  ///   }
  /// }
  Future<Map<String, dynamic>> getUser() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      print('👤 Fetching user data...');
      
      // Note: This endpoint uses publicApiBaseUrl (no /v1)
      final response = await http
          .get(
            Uri.parse('${ApiConfig.publicApiBaseUrl}${ApiConfig.getUser}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      print('📬 Get User Response: ${response.statusCode}');
      
      return _handleResponse(response);
    } catch (e) {
      print('❌ Get User Error: $e');
      return _handleError(e);
    }
  }

  /// Update User Profile
  /// POST https://btm.nigeriaenergysummit.com/api/v1/admin/update-user
  /// 
  /// Requires: Authorization header with Bearer token
  /// 
  /// Request Body: {
  ///   "full_name": "Updated Name",
  ///   "email": "updated@email.com",
  ///   "phone": "+234...",
  ///   "company": "Company Name",
  ///   "job_title": "CEO",
  ///   ...
  /// }
  Future<Map<String, dynamic>> updateUser(Map<String, dynamic> userData) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      print('✏️ Updating user profile...');
      print('📦 Data: $userData');
      
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.updateUser}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(userData),
          )
          .timeout(ApiConfig.timeout);

      print('📬 Update User Response: ${response.statusCode}');
      
      return _handleResponse(response);
    } catch (e) {
      print('❌ Update User Error: $e');
      return _handleError(e);
    }
  }

  /// Update FCM Token (for push notifications)
  /// POST https://btm.nigeriaenergysummit.com/api/v1/admin/update-fcm-token
  /// 
  /// Requires: Authorization header with Bearer token
  /// 
  /// Request Body: { "fcm_token": "firebase_token_here" }
  Future<Map<String, dynamic>> updateFcmToken({required String fcmToken}) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      print('🔔 Updating FCM token...');
      
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.updateFcmToken}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode({'fcm_token': fcmToken}),
          )
          .timeout(ApiConfig.timeout);

      print('📬 Update FCM Token Response: ${response.statusCode}');
      
      return _handleResponse(response);
    } catch (e) {
      print('❌ Update FCM Token Error: $e');
      return _handleError(e);
    }
  }

  // 📅 EVENT METHODS (Public - No Auth Required)

  /// Get All Agendas
  /// GET https://btm.nigeriaenergysummit.com/api/agendas
  /// 
  /// Public endpoint - no authentication required
  /// 
  /// Expected Response:
  /// {
  ///   "success": true,
  ///   "data": [
  ///     {
  ///       "id": 1,
  ///       "title": "Opening Ceremony",
  ///       "description": "...",
  ///       "start_time": "2025-01-15 09:00:00",
  ///       "end_time": "2025-01-15 10:00:00",
  ///       "venue": "Main Hall",
  ///       "speaker": "...",
  ///       ...
  ///     },
  ///     ...
  ///   ]
  /// }
  Future<Map<String, dynamic>> getAgendas() async {
    try {
      print('📅 Fetching agendas...');
      
      // Public endpoint
      final response = await http
          .get(
            Uri.parse('${ApiConfig.publicApiBaseUrl}${ApiConfig.agendas}'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.timeout);

      print('📬 Get Agendas Response: ${response.statusCode}');
      
      return _handleResponse(response);
    } catch (e) {
      print('❌ Get Agendas Error: $e');
      return _handleError(e);
    }
  }

  /// Get Single Agenda by ID
  /// GET https://btm.nigeriaenergysummit.com/api/agendas/{id}
  /// 
  /// Public endpoint - no authentication required
  Future<Map<String, dynamic>> getAgendaById(String id) async {
    try {
      print('📅 Fetching agenda ID: $id');
      
      final response = await http
          .get(
            Uri.parse('${ApiConfig.publicApiBaseUrl}${ApiConfig.agendaById(id)}'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.timeout);

      print('📬 Get Agenda Response: ${response.statusCode}');
      
      return _handleResponse(response);
    } catch (e) {
      print('❌ Get Agenda Error: $e');
      return _handleError(e);
    }
  }

  /// Get All Sponsor Partners
  /// GET https://btm.nigeriaenergysummit.com/api/sponsor-partners
  /// 
  /// Public endpoint - no authentication required
  /// 
  /// Expected Response:
  /// {
  ///   "success": true,
  ///   "data": [
  ///     {
  ///       "id": 1,
  ///       "name": "Sponsor Company",
  ///       "logo": "https://...",
  ///       "category": "Platinum",
  ///       "website": "https://...",
  ///       "description": "...",
  ///       ...
  ///     },
  ///     ...
  ///   ]
  /// }
  Future<Map<String, dynamic>> getSponsorPartners() async {
    try {
      print('🤝 Fetching sponsor partners...');
      
      final response = await http
          .get(
            Uri.parse('${ApiConfig.publicApiBaseUrl}${ApiConfig.sponsorPartners}'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.timeout);

      print('📬 Get Sponsors Response: ${response.statusCode}');
      
      return _handleResponse(response);
    } catch (e) {
      print('❌ Get Sponsors Error: $e');
      return _handleError(e);
    }
  }

  // 🛠️ HELPER METHODS

  /// Handle HTTP response
  Map<String, dynamic> _handleResponse(http.Response response) {
    print('📊 Response Status: ${response.statusCode}');
    print('📦 Response Body: ${response.body}');
    
    try {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Success response
        return {
          'success': true,
          'message': data['message'] ?? 'Request successful',
          'data': data['data'] ?? data,
          'statusCode': response.statusCode,
        };
      } else {
        // Error response
        return {
          'success': false,
          'message': data['message'] ?? 'Request failed',
          'error': data['error'] ?? data,
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      print('❌ JSON Parse Error: $e');
      return {
        'success': false,
        'message': 'Invalid response format from server',
        'error': e.toString(),
        'statusCode': response.statusCode,
      };
    }
  }

  // 👥 PROFILES METHODS

  /// Fetch all profiles
  /// GET /admin/profiles
  Future<Map<String, dynamic>> getProfiles() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Fetching all profiles...');
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.profiles}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Fetch single profile by ID
  /// GET /admin/profiles/{id}
  Future<Map<String, dynamic>> getProfileById(String id) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Fetching profile ID: $id');
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.profileById(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Update profile
  /// PUT /admin/profiles/{id}
  Future<Map<String, dynamic>> updateProfileById(String id, Map<String, dynamic> data) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Updating profile ID: $id');
      final response = await http
          .put(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.updateProfileById(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Edit profile
  /// POST /admin/profiles/{id}/edit
  Future<Map<String, dynamic>> editProfile(String id, Map<String, dynamic> data) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Editing profile ID: $id');
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.editProfile(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // 🤝 CONNECTIONS METHODS (Networking)

  /// Send connection request
  /// POST /admin/connections
  Future<Map<String, dynamic>> sendConnectionRequest(Map<String, dynamic> data) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Sending connection request...');
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.connections}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Get user connections
  /// GET /admin/connections
  Future<Map<String, dynamic>> getConnections() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Fetching user connections...');
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.getConnections}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Get pending connection requests
  /// GET /admin/connections/pending
  Future<Map<String, dynamic>> getPendingConnections() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Fetching pending connections...');
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.pendingConnections}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Accept connection request
  /// POST /admin/connections/{id}/accept
  Future<Map<String, dynamic>> acceptConnectionRequest(String id) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Accepting connection ID: $id');
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.acceptConnection(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Reject connection request
  /// POST /admin/connections/{id}/reject
  Future<Map<String, dynamic>> rejectConnectionRequest(String id) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Rejecting connection ID: $id');
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.rejectConnection(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // 📡 LIVE FEED METHODS

  /// Get latest event updates
  /// GET /admin/event-updates
  Future<Map<String, dynamic>> getEventUpdates() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Fetching event updates...');
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.eventUpdates}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Fetch live feeds
  /// GET /admin/live-feeds
  Future<Map<String, dynamic>> getLiveFeeds() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Fetching live feeds...');
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.liveFeeds}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Create live feed
  /// POST /admin/live-feeds
  Future<Map<String, dynamic>> createLiveFeed(Map<String, dynamic> data) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Creating live feed...');
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.liveFeeds}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Fetch single live feed
  /// GET /admin/live-feeds/{id}
  Future<Map<String, dynamic>> getLiveFeedById(String id) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Fetching live feed ID: $id');
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.liveFeedById(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Update live feed
  /// PUT /admin/live-feeds/{id}
  Future<Map<String, dynamic>> updateLiveFeed(String id, Map<String, dynamic> data) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Updating live feed ID: $id');
      final response = await http
          .put(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.liveFeedById(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Delete live feed
  /// DELETE /admin/live-feeds/{id}
  Future<Map<String, dynamic>> deleteLiveFeed(String id) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Deleting live feed ID: $id');
      final response = await http
          .delete(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.liveFeedById(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Fetch live feed updates
  /// GET /admin/live-feeds/updates
  Future<Map<String, dynamic>> getLiveFeedUpdates() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Fetching live feed updates...');
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.liveFeedUpdates}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // 🎤 SPEAKERS METHODS

  /// Upload speaker media
  /// POST /admin/speakers/media
  Future<Map<String, dynamic>> uploadSpeakerMedia(Map<String, dynamic> data) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Uploading speaker media...');
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.speakerMedia}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// List all speakers
  /// GET /admin/speakers
  Future<Map<String, dynamic>> getSpeakers() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Fetching speakers...');
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.speakersAdmin}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Create speaker
  /// POST /admin/speakers
  Future<Map<String, dynamic>> createSpeaker(Map<String, dynamic> data) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Creating speaker...');
      final response = await http
          .post(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.speakersAdmin}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Show single speaker
  /// GET /admin/speakers/{id}
  Future<Map<String, dynamic>> getSpeakerById(String id) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Fetching speaker ID: $id');
      final response = await http
          .get(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.speakerById(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Update speaker
  /// PUT /admin/speakers/{id}
  Future<Map<String, dynamic>> updateSpeaker(String id, Map<String, dynamic> data) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Updating speaker ID: $id');
      final response = await http
          .put(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.speakerById(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Delete speaker
  /// DELETE /admin/speakers/{id}
  Future<Map<String, dynamic>> deleteSpeaker(String id) async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      print('📡 Deleting speaker ID: $id');
      final response = await http
          .delete(
            Uri.parse('${ApiConfig.apiBaseUrl}${ApiConfig.speakerById(id)}'),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Handle errors (network, timeout, etc.)
  Map<String, dynamic> _handleError(dynamic error) {
    String errorMessage = 'An unexpected error occurred';
    String errorType = error.runtimeType.toString();

    // Detect specific error types
    if (error.toString().contains('SocketException') ||
        error.toString().contains('Failed host lookup')) {
      errorMessage = 'Cannot connect to server. Please check your internet connection.';
    } else if (error.toString().contains('TimeoutException')) {
      errorMessage = 'Request timeout. Server is not responding.';
    } else if (error.toString().contains('ClientException')) {
      errorMessage = 'Cannot reach server. Please check:\n• Your internet connection\n• Server is running\n• API URL is correct';
    } else if (error.toString().contains('FormatException')) {
      errorMessage = 'Server returned invalid data. Please contact support.';
    } else if (error.toString().contains('HandshakeException') ||
        error.toString().contains('CERTIFICATE_VERIFY_FAILED')) {
      errorMessage = 'SSL Certificate error. Server security certificate is invalid.';
    }

    print('❌ API Error Type: $errorType');
    print('❌ API Error: $error');

    return {
      'success': false,
      'message': errorMessage,
      'error': error.toString(),
      'errorType': errorType,
    };
  }
}

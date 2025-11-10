/// Digital Nigeria 2025 - API Configuration
/// 
/// This file contains all API endpoints and configuration

class ApiConfig {
  // 🌍 PRODUCTION API BASE URLS
  static const String baseUrlV1 = 'https://btm.bcommz.com/api/v1';
  static const String baseUrlPublic = 'https://btm.bcommz.com/api';
  
  // 🔧 Development fallback (local testing)
  static const String localBaseUrl = 'http://192.168.100.93:8000/api/v1';
  
  // 🎯 Use PRODUCTION by default
  static const bool isProduction = true;
  
  // Base URL getter
  static String get apiBaseUrl => isProduction ? baseUrlV1 : localBaseUrl;
  static String get publicApiBaseUrl => isProduction ? baseUrlPublic : localBaseUrl;
  
  // 🔐 AUTHENTICATION ENDPOINTS
  static const String qrLogin = '/admin/login/qr';  // POST - QR Code Login (Primary)
  static const String logout = '/admin/logout';      // POST - Logout
  
  // 👤 USER ENDPOINTS (Authenticated)
  static const String getUser = '/user';                        // GET - Get authenticated user
  static const String updateUser = '/admin/update-user';        // POST - Update user profile
  static const String updateFcmToken = '/admin/update-fcm-token'; // POST - Save FCM push token
  
  // 📅 EVENT ENDPOINTS (Public)
  static const String agendas = '/agendas';           // GET - Fetch all agendas
  static String agendaById(String id) => '/agendas/$id'; // GET - Fetch single agenda
  
  // 🤝 SPONSORS ENDPOINT (Public)
  static const String sponsorPartners = '/sponsor-partners'; // GET - Fetch all sponsors
  
  // 👥 PROFILES ENDPOINTS (Authenticated)
  static const String profiles = '/admin/profiles';                        // GET - Fetch all profiles
  static String profileById(String id) => '/admin/profiles/$id';           // GET - Fetch single profile
  static String updateProfileById(String id) => '/admin/profiles/$id';     // PUT - Update profile
  static String editProfile(String id) => '/admin/profiles/$id/edit';      // POST - Edit profile
  
  // 🤝 CONNECTIONS ENDPOINTS (Networking - Authenticated)
  static const String connections = '/admin/connections';              // POST - Send connection request
  static const String getConnections = '/admin/connections';           // GET - Get user connections
  static const String pendingConnections = '/admin/connections/pending'; // GET - Get pending requests
  static String acceptConnection(String id) => '/admin/connections/$id/accept'; // POST - Accept connection
  static String rejectConnection(String id) => '/admin/connections/$id/reject'; // POST - Reject connection
  
  // 📡 LIVE FEED ENDPOINTS (Authenticated)
  static const String eventUpdates = '/event-updates';           // GET - Get latest event updates
  static const String liveFeeds = '/admin/live-feeds';                 // GET - Fetch live feeds (also POST - Create)
  static String liveFeedById(String id) => '/admin/live-feeds/$id';    // GET - Fetch single (also PUT - Update, DELETE)
  static const String liveFeedUpdates = '/admin/live-feeds/updates';   // GET - Fetch live feed updates
  
  // 🎤 SPEAKERS ENDPOINTS (Authenticated)
  static const String speakerMedia = '/admin/speakers/media';          // POST - Upload speaker media
  static const String speakersAdmin = '/admin/speakers';               // GET - List speakers (also POST - Create)
  static String speakerById(String id) => '/admin/speakers/$id';       // GET - Show single (also PUT - Update, DELETE)
  
  // �📛 LEGACY ENDPOINTS (For backward compatibility with old login_screen_brand.dart)
  // ⚠️ These are deprecated - use ApiServiceV2 for new code
  static const String login = '/auth/login';              // DEPRECATED - Use qrLogin instead
  static const String register = '/auth/register';        // DEPRECATED - No longer supported
  static const String forgotPassword = '/admin/forgot-password'; // DEPRECATED
  static const String validateToken = '/auth/validate-token';   // DEPRECATED
  static const String getTiers = '/registration/tiers';          // DEPRECATED
  static const String userProfile = '/user/profile';             // DEPRECATED - Use getUser instead
  static const String updateProfile = '/user/update';            // DEPRECATED - Use updateUser instead
  static const String eventInfo = '/event/info';                 // DEPRECATED
  static const String speakers = '/event/speakers';              // DEPRECATED
  static const String verifyPayment = '/registration/verify-payment'; // DEPRECATED
  
  // Paystack integration
  static const String paystackPublicKey = 'pk_test_25fe587756913b0145028b58b5a174db21ce9f18';
  static const String paystackSecretKey = 'sk_test_43e8b2a8425443186d1d3e8f4a4654f9e4173919';
  
  // Request timeout
  static const Duration timeout = Duration(seconds: 30);
  
  // Headers
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'X-App-Version': '1.0.0',
    'X-Platform': 'mobile',
  };
  
  static Map<String, String> getAuthHeaders(String token) => {
    ...headers,
    'Authorization': 'Bearer $token',
  };
}

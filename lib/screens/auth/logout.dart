// auth/logout helper (e.g., in a Profile screen or Auth service)
import '../utils/cache_service.dart';
import '../utils/token_manager.dart';

Future<void> logoutAndWipe() async {
  await TokenManager.clearToken();
  await CacheService.clearEventCaches();
  // then route to login
   Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
}

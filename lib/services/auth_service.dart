import 'strapi_service.dart';
import '../models/user.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(
      String identifier, String password) async {
    final res = await StrapiService.login(identifier, password);
    final jwt = res['jwt'] as String?;
    final userData = res['user'] as Map<String, dynamic>?;
    if (jwt == null || userData == null) {
      throw StrapiException(0, 'ข้อมูลการเข้าสู่ระบบไม่ถูกต้อง');
    }
    return {'jwt': jwt, 'user': AppUser.fromJson(userData)};
  }

  static Future<Map<String, dynamic>> register(
      String username, String email, String password) async {
    final res = await StrapiService.register(username, email, password);
    final jwt = res['jwt'] as String?;
    final userData = res['user'] as Map<String, dynamic>?;
    if (jwt == null || userData == null) {
      throw StrapiException(0, 'การสมัครสมาชิกล้มเหลว');
    }
    return {'jwt': jwt, 'user': AppUser.fromJson(userData)};
  }
}

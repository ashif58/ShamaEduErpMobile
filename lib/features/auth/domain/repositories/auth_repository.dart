import '../entities/auth_session.dart';

abstract class AuthRepository {
  Future<AuthSession> login({
    required String schoolCode,
    required String userId,
    required String password,
    required bool rememberMe,
  });

  Future<void> logout();

  Future<void> requestPasswordResetOtp({
    required String schoolCode,
    required String userIdentifier,
  });

  Future<({String schoolCode, String userId, bool rememberMe})>
      loadRememberedLogin();
}

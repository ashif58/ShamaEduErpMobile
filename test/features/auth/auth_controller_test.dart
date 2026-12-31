import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shama_eduerp_mobile/core/network/api_exception.dart';
import 'package:shama_eduerp_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:shama_eduerp_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:shama_eduerp_mobile/features/auth/presentation/controllers/auth_controller.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  late AuthController controller;

  setUp(() {
    repo = MockAuthRepository();
    controller = AuthController(repo);
  });

  test('login succeeds and stores authenticated session', () async {
    const session = AuthSession(
      accessToken: 'access-123',
      refreshToken: 'refresh-456',
      userId: 7,
      userName: 'demo',
      email: 'demo@school.edu',
      fullName: 'Demo User',
      roles: [UserRole(roleId: 1, roleCode: 'PARENT', roleName: 'Parent')],
      tenant: TenantInfo(
        tenantId: 1,
        schoolCode: 'SHAMA0001',
        schoolName: 'Shama Public School',
        theme: TenantThemeSummary(
          primaryColor: '#4F46E5',
          secondaryColor: '#0F172A',
          logoUrl: '',
        ),
      ),
    );

    when(
      () => repo.login(
        schoolCode: 'SHAMA0001',
        userId: 'demo',
        password: 'password',
        rememberMe: true,
      ),
    ).thenAnswer((_) async => session);

    final result = await controller.login(
      schoolCode: 'SHAMA0001',
      userId: 'demo',
      password: 'password',
      rememberMe: true,
    );

    expect(result, isTrue);
    expect(controller.state.isAuthenticated, isTrue);
    expect(controller.state.session?.tenant.schoolCode, 'SHAMA0001');
  });

  test('login failure exposes API error message cleanly', () async {
    when(
      () => repo.login(
        schoolCode: 'BAD',
        userId: 'demo',
        password: 'wrong',
        rememberMe: false,
      ),
    ).thenThrow(
      const ApiException(message: 'Invalid credentials.', statusCode: 401),
    );

    final result = await controller.login(
      schoolCode: 'BAD',
      userId: 'demo',
      password: 'wrong',
      rememberMe: false,
    );

    expect(result, isFalse);
    expect(controller.state.isAuthenticated, isFalse);
    expect(controller.state.errorMessage, 'Invalid credentials.');
  });
}

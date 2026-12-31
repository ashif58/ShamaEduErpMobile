class UserRole {
  const UserRole({
    required this.roleId,
    required this.roleCode,
    required this.roleName,
  });

  final int roleId;
  final String roleCode;
  final String roleName;

  factory UserRole.fromJson(Map<String, dynamic> json) => UserRole(
        roleId: (json['roleId'] as num?)?.toInt() ?? 0,
        roleCode: json['roleCode'] as String? ?? '',
        roleName: json['roleName'] as String? ?? '',
      );
}

class TenantThemeSummary {
  const TenantThemeSummary({
    required this.primaryColor,
    required this.secondaryColor,
    required this.logoUrl,
  });

  final String primaryColor;
  final String secondaryColor;
  final String logoUrl;

  factory TenantThemeSummary.fromJson(Map<String, dynamic> json) =>
      TenantThemeSummary(
        primaryColor: json['primaryColor'] as String? ?? '',
        secondaryColor: json['secondaryColor'] as String? ?? '',
        logoUrl: json['logoUrl'] as String? ?? '',
      );
}

class TenantInfo {
  const TenantInfo({
    required this.tenantId,
    required this.schoolCode,
    required this.schoolName,
    required this.theme,
  });

  final int tenantId;
  final String schoolCode;
  final String schoolName;
  final TenantThemeSummary theme;

  factory TenantInfo.fromJson(Map<String, dynamic> json) => TenantInfo(
        tenantId: (json['tenantId'] as num?)?.toInt() ?? 0,
        schoolCode: json['schoolCode'] as String? ?? '',
        schoolName: json['schoolName'] as String? ?? '',
        theme: TenantThemeSummary.fromJson(
          (json['theme'] as Map<String, dynamic>?) ?? const {},
        ),
      );
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.userName,
    required this.email,
    required this.fullName,
    required this.roles,
    required this.tenant,
    this.avatarUrl,
  });

  final String accessToken;
  final String refreshToken;
  final int userId;
  final String userName;
  final String email;
  final String fullName;
  final List<UserRole> roles;
  final TenantInfo tenant;
  final String? avatarUrl;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final rawRoles = (json['roles'] as List<dynamic>?) ?? const [];
    return AuthSession(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      userName: json['userName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      roles: rawRoles
          .whereType<Map<String, dynamic>>()
          .map(UserRole.fromJson)
          .toList(),
      tenant: TenantInfo.fromJson(
        (json['tenant'] as Map<String, dynamic>?) ?? const {},
      ),
      avatarUrl: json['avatarUrl'] as String?,
    );
  }
}

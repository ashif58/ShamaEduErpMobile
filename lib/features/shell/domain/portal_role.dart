import '../../auth/domain/entities/auth_session.dart';

enum PortalRole {
  parent,
  student,
  teacher,
  admin,
}

extension PortalRoleLabel on PortalRole {
  String get displayName => switch (this) {
        PortalRole.parent => 'Parent',
        PortalRole.student => 'Student',
        PortalRole.teacher => 'Teacher',
        PortalRole.admin => 'Administrator',
      };
}

PortalRole resolvePortalRole(List<UserRole> roles) {
  final tokens = roles
      .expand((r) => [r.roleCode, r.roleName])
      .map((s) => s.trim().toUpperCase())
      .toList();

  if (tokens.any((t) => t.contains('TEACHER') || t.contains('FACULTY'))) {
    return PortalRole.teacher;
  }
  if (tokens.any((t) => t.contains('PARENT') || t.contains('GUARDIAN'))) {
    return PortalRole.parent;
  }
  if (tokens.any((t) => t.contains('STUDENT'))) {
    return PortalRole.student;
  }
  return PortalRole.admin;
}

PortalRole resolvePortalRoleFromRole(UserRole? role) {
  if (role == null) return PortalRole.admin;
  return resolvePortalRole([role]);
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shama_eduerp_mobile/core/platform/platform_models.dart';
import 'package:shama_eduerp_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:shama_eduerp_mobile/features/shell/domain/portal_role.dart';

void main() {
  group('resolvePortalRole', () {
    test('maps role codes and names to portal roles', () {
      expect(
        resolvePortalRole([
          const UserRole(roleId: 1, roleCode: 'PARENT', roleName: 'Parent'),
        ]),
        PortalRole.parent,
      );
      expect(
        resolvePortalRole([
          const UserRole(roleId: 2, roleCode: 'STD', roleName: 'Student'),
        ]),
        PortalRole.student,
      );
      expect(
        resolvePortalRole([
          const UserRole(roleId: 3, roleCode: 'TEACHER', roleName: 'Faculty'),
        ]),
        PortalRole.teacher,
      );
      expect(
        resolvePortalRole([
          const UserRole(roleId: 4, roleCode: 'ADMIN', roleName: 'Principal'),
        ]),
        PortalRole.admin,
      );
    });
  });

  group('PlatformBroadcast', () {
    test('parses UTC timestamps and severity cleanly', () {
      final b = PlatformBroadcast.fromJson({
        'broadcastId': 'abc-123',
        'title': 'Scheduled Maintenance',
        'message': 'App will update tonight.',
        'severity': 'WARNING',
        'isDismissible': false,
        'startsAtUtc': '2026-12-28T10:00:00Z',
      });

      expect(b.broadcastId, 'abc-123');
      expect(b.severity, 'warning');
      expect(b.isDismissible, isFalse);
      expect(b.startsAtUtc?.isUtc, isTrue);
    });
  });
}

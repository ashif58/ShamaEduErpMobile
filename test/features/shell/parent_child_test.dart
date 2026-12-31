import 'package:flutter_test/flutter_test.dart';
import 'package:shama_eduerp_mobile/core/auth/permissions_provider.dart';
import 'package:shama_eduerp_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:shama_eduerp_mobile/features/shell/data/parent_child.dart';
import 'package:shama_eduerp_mobile/features/shell/domain/portal_role.dart';

void main() {
  group('ParentChild', () {
    test('keeps attendancePct null when unmarked', () {
      final child = ParentChild.fromJson({
        'studentId': 101,
        'fullName': 'Aarav Sharma',
        'admissionNo': 'ADM-101',
        'className': 'LKG',
        'sectionName': 'Section A',
        'attendancePct': null,
        'totalPendingDues': 2500,
        'totalOverdueDues': 1000,
        'duesStatus': 'RED',
      });

      expect(child.studentId, 101);
      expect(child.attendancePct, isNull);
      expect(child.classLabel, 'LKG - Section A');
      expect(child.totalPendingDues, 2500.0);
      expect(child.duesStatus, 'RED');
    });

    test('parses numeric attendancePct when present', () {
      final child = ParentChild.fromJson({
        'studentId': 102,
        'fullName': 'Diya Sharma',
        'className': 'Class 2',
        'sectionName': 'Section B',
        'attendancePct': 87.5,
      });

      expect(child.attendancePct, 87.5);
      expect(child.classLabel, 'Class 2 - Section B');
    });
  });

  group('ParentChildrenState multi-child selection', () {
    const child1 = ParentChild(
      studentId: 1,
      fullName: 'Aarav Sharma',
      className: 'LKG',
      sectionName: 'A',
    );
    const child2 = ParentChild(
      studentId: 2,
      fullName: 'Diya Sharma',
      className: 'Class 2',
      sectionName: 'B',
    );

    test('defaults to first child and switches cleanly', () {
      const initial = ParentChildrenState(
        children: [child1, child2],
        hasFetched: true,
      );
      expect(initial.selectedChild?.studentId, 1);

      final switched = initial.copyWith(selectedStudentId: 2);
      expect(switched.selectedChild?.studentId, 2);
      expect(switched.selectedChild?.fullName, 'Diya Sharma');
    });
  });

  group('PermissionsState activeRole resolution', () {
    test('uses activeRole over session role priority for dual-role users', () {
      const teacherRole = UserRole(
        roleId: 10,
        roleCode: 'TEACHER',
        roleName: 'Teacher',
      );
      const parentRole = UserRole(
        roleId: 20,
        roleCode: 'PARENT',
        roleName: 'Parent',
      );

      const asParent = PermissionsState(
        roles: [teacherRole, parentRole],
        activeRole: parentRole,
      );
      expect(
        asParent.resolveActivePortalRole([teacherRole, parentRole]),
        PortalRole.parent,
      );

      const asTeacher = PermissionsState(
        roles: [teacherRole, parentRole],
        activeRole: teacherRole,
      );
      expect(
        asTeacher.resolveActivePortalRole([teacherRole, parentRole]),
        PortalRole.teacher,
      );
    });
  });
}

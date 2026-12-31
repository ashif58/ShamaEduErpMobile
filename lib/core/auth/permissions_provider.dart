import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/entities/auth_session.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/shell/domain/portal_role.dart';
import '../network/dio_provider.dart';

class MenuPageItem {
  const MenuPageItem({
    required this.pageCode,
    required this.pageName,
    required this.route,
    this.icon = '',
    this.permissions = const [],
  });

  final String pageCode;
  final String pageName;
  final String route;
  final String icon;
  final List<String> permissions;

  factory MenuPageItem.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'] ?? json['Permissions'];
    final perms = rawPerms is List
        ? rawPerms.map((e) => e.toString().toUpperCase()).toList()
        : const <String>[];
    return MenuPageItem(
      pageCode: (json['pageCode'] ?? json['PageCode'] ?? '').toString(),
      pageName: (json['pageName'] ?? json['PageName'] ?? '').toString(),
      route: (json['route'] ?? json['Route'] ?? '').toString(),
      icon: (json['icon'] ?? json['Icon'] ?? '').toString(),
      permissions: perms,
    );
  }
}

class MenuModuleItem {
  const MenuModuleItem({
    required this.moduleCode,
    required this.moduleName,
    this.icon = '',
    this.pages = const [],
  });

  final String moduleCode;
  final String moduleName;
  final String icon;
  final List<MenuPageItem> pages;

  factory MenuModuleItem.fromJson(Map<String, dynamic> json) {
    final rawPages = json['pages'] ?? json['Pages'];
    final pages = <MenuPageItem>[];
    if (rawPages is List) {
      for (final entry in rawPages) {
        if (entry is Map<String, dynamic>) {
          pages.add(MenuPageItem.fromJson(entry));
        }
      }
    }
    return MenuModuleItem(
      moduleCode: (json['moduleCode'] ?? json['ModuleCode'] ?? '').toString(),
      moduleName: (json['moduleName'] ?? json['ModuleName'] ?? '').toString(),
      icon: (json['icon'] ?? json['Icon'] ?? '').toString(),
      pages: pages,
    );
  }
}

class PermissionsState {
  const PermissionsState({
    this.roles = const [],
    this.activeRole,
    this.menu = const [],
    this.permissions = const {},
    this.isLoading = false,
    this.isLoaded = false,
    this.errorMessage,
  });

  final List<UserRole> roles;
  final UserRole? activeRole;
  final List<MenuModuleItem> menu;
  final Map<String, List<String>> permissions;
  final bool isLoading;
  final bool isLoaded;
  final String? errorMessage;

  PortalRole resolveActivePortalRole(List<UserRole> fallbackRoles) {
    if (activeRole != null) {
      return resolvePortalRole([activeRole!]);
    }
    if (roles.isNotEmpty) {
      return resolvePortalRole(roles);
    }
    return resolvePortalRole(fallbackRoles);
  }

  bool hasPermission(String pageCode, [String action = 'VIEW']) {
    final key = pageCode.trim().toUpperCase();
    final targetAction = action.trim().toUpperCase();
    for (final entry in permissions.entries) {
      if (entry.key.trim().toUpperCase() == key) {
        return entry.value.any((a) => a.toUpperCase() == targetAction);
      }
    }
    return false;
  }

  PermissionsState copyWith({
    List<UserRole>? roles,
    UserRole? activeRole,
    List<MenuModuleItem>? menu,
    Map<String, List<String>>? permissions,
    bool? isLoading,
    bool? isLoaded,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PermissionsState(
      roles: roles ?? this.roles,
      activeRole: activeRole ?? this.activeRole,
      menu: menu ?? this.menu,
      permissions: permissions ?? this.permissions,
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final permissionsProvider =
    StateNotifierProvider<PermissionsController, PermissionsState>((ref) {
  final controller = PermissionsController(ref.watch(dioProvider));

  ref.listen<AuthState>(
    authControllerProvider,
    (prev, next) {
      if (next.session != null &&
          prev?.session?.accessToken != next.session?.accessToken) {
        controller.seedFromSession(next.session!.roles);
        controller.refresh();
      } else if (next.session == null && prev?.session != null) {
        controller.clear();
      }
    },
    fireImmediately: true,
  );

  return controller;
});

class PermissionsController extends StateNotifier<PermissionsState> {
  PermissionsController(this._dio) : super(const PermissionsState());

  final Dio _dio;

  void seedFromSession(List<UserRole> sessionRoles) {
    if (sessionRoles.isEmpty) return;
    final currentActive = state.activeRole;
    final matchedActive = currentActive != null
        ? sessionRoles
            .where((r) => r.roleId == currentActive.roleId)
            .firstOrNull
        : null;
    state = state.copyWith(
      roles: sessionRoles,
      activeRole: matchedActive ?? sessionRoles.first,
    );
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/Account/my-permissions');
      final rawData = response.data?['data'];
      if (rawData is! Map<String, dynamic>) {
        state = state.copyWith(isLoading: false, isLoaded: true);
        return;
      }

      final rawRoles = rawData['roles'] ?? rawData['Roles'];
      final roles = <UserRole>[];
      if (rawRoles is List) {
        for (final entry in rawRoles) {
          if (entry is Map<String, dynamic>) {
            roles.add(UserRole.fromJson(entry));
          }
        }
      }

      final rawMenu = rawData['menu'] ?? rawData['Menu'];
      final menu = <MenuModuleItem>[];
      if (rawMenu is List) {
        for (final entry in rawMenu) {
          if (entry is Map<String, dynamic>) {
            menu.add(MenuModuleItem.fromJson(entry));
          }
        }
      }

      final rawPerms = rawData['permissions'] ?? rawData['Permissions'];
      final perms = <String, List<String>>{};
      if (rawPerms is Map) {
        for (final entry in rawPerms.entries) {
          final value = entry.value;
          if (value is List) {
            perms[entry.key.toString()] =
                value.map((e) => e.toString().toUpperCase()).toList();
          }
        }
      }

      final effectiveRoles = roles.isNotEmpty ? roles : state.roles;
      final currentActive = state.activeRole;
      final nextActive = currentActive != null
          ? effectiveRoles
                  .where((r) => r.roleId == currentActive.roleId)
                  .firstOrNull ??
              (effectiveRoles.isNotEmpty ? effectiveRoles.first : null)
          : (effectiveRoles.isNotEmpty ? effectiveRoles.first : null);

      state = PermissionsState(
        roles: effectiveRoles,
        activeRole: nextActive,
        menu: menu,
        permissions: perms,
        isLoading: false,
        isLoaded: true,
      );
    } on DioException catch (err) {
      // Keep seeded session roles so navigation stays usable offline.
      state = state.copyWith(
        isLoading: false,
        errorMessage: err.message ?? 'Could not refresh permissions.',
      );
    }
  }

  void selectRole(UserRole role) {
    state = state.copyWith(activeRole: role);
  }

  void clear() {
    state = const PermissionsState();
  }
}

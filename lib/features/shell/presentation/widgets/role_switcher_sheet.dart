import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/permissions_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/portal_role.dart';

/// Shared bottom sheet for switching active portal role on multi-role accounts.
Future<void> showRoleSwitcherSheet(
  BuildContext context,
  WidgetRef ref, {
  bool isInitialPrompt = false,
  VoidCallback? onSwitched,
}) {
  final permsState = ref.read(permissionsProvider);
  if (permsState.roles.length <= 1) return Future.value();

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isInitialPrompt ? 'Continue as' : 'Switch Role',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                if (isInitialPrompt)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'Your account has multiple roles. Choose which portal to open.',
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (final r in permsState.roles)
            ListTile(
              leading: Icon(
                r.roleId == permsState.activeRole?.roleId
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: Theme.of(ctx).colorScheme.primary,
              ),
              title: Text(r.roleName.isNotEmpty ? r.roleName : r.roleCode),
              subtitle: Text(resolvePortalRoleFromRole(r).displayName),
              onTap: () {
                ref.read(permissionsProvider.notifier).selectRole(r);
                onSwitched?.call();
                Navigator.of(ctx).pop();
              },
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    ),
  );
}

/// Compact circular role-switcher button (using Material's
/// `switch_account_rounded` icon) for multi-role accounts such as
/// Teacher + Parent. When [fallbackIcon] is provided, single-role users see
/// that static icon in the same spot so dashboard headers stay balanced.
class RoleSwitchPill extends ConsumerWidget {
  const RoleSwitchPill({
    super.key,
    required this.currentRole,
    this.padding = EdgeInsets.zero,
    this.fallbackIcon,
    this.size = 36,
    this.onSwitched,
  });

  final PortalRole currentRole;
  final EdgeInsetsGeometry padding;
  final IconData? fallbackIcon;
  final double size;
  final VoidCallback? onSwitched;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roleCount = ref.watch(
      permissionsProvider.select((s) => s.roles.length),
    );
    final brand = context.brand;

    if (roleCount <= 1) {
      if (fallbackIcon == null) return const SizedBox.shrink();
      return Padding(
        padding: padding,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: brand.brandSoftBg,
            shape: BoxShape.circle,
          ),
          child: Icon(
            fallbackIcon,
            size: size * 0.52,
            color: brand.brandAccent,
          ),
        ),
      );
    }

    return Padding(
      padding: padding,
      child: Tooltip(
        message: 'Switch role (${currentRole.displayName})',
        child: Material(
          color: brand.brandSoftBg,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: () => showRoleSwitcherSheet(
              context,
              ref,
              onSwitched: onSwitched,
            ),
            customBorder: const CircleBorder(),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: brand.brandAccent.withValues(alpha: 0.28),
                ),
              ),
              child: Icon(
                Icons.switch_account_rounded,
                size: size * 0.52,
                color: brand.brandAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

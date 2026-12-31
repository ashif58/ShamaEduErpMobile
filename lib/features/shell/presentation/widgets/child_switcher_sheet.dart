import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/parent_child.dart';

Future<void> showChildSwitcherSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => const _ChildSwitcherSheetContent(),
  );
}

class _ChildSwitcherSheetContent extends ConsumerWidget {
  const _ChildSwitcherSheetContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(parentChildrenProvider);
    final selectedId = state.selectedChild?.studentId;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Child',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (state.isLoading && state.children.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.children.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'No linked children were found for this account yet.',
                      ),
                    ),
                  ],
                ),
              )
            else
              ...state.children.map((child) {
                final isSelected = child.studentId == selectedId;
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                              .dividerColor
                              .withValues(alpha: 0.4),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        child.fullName.isNotEmpty
                            ? child.fullName[0].toUpperCase()
                            : 'S',
                      ),
                    ),
                    title: Text(
                      child.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${child.classLabel}${child.admissionNo.isNotEmpty ? ' • ${child.admissionNo}' : ''}',
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      ref
                          .read(parentChildrenProvider.notifier)
                          .selectChild(child.studentId);
                      Navigator.of(context).pop();
                    },
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

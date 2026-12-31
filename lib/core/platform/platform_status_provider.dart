import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../network/dio_provider.dart';
import 'platform_models.dart';

class PlatformStatusState {
  const PlatformStatusState({
    this.broadcasts = const [],
    this.dismissedIds = const {},
    this.maintenance = const PlatformMaintenanceState(),
    this.isLoading = false,
  });

  final List<PlatformBroadcast> broadcasts;
  final Set<String> dismissedIds;
  final PlatformMaintenanceState maintenance;
  final bool isLoading;

  List<PlatformBroadcast> get visibleBroadcasts => broadcasts
      .where((b) => !b.isDismissible || !dismissedIds.contains(b.broadcastId))
      .toList();

  PlatformStatusState copyWith({
    List<PlatformBroadcast>? broadcasts,
    Set<String>? dismissedIds,
    PlatformMaintenanceState? maintenance,
    bool? isLoading,
  }) {
    return PlatformStatusState(
      broadcasts: broadcasts ?? this.broadcasts,
      dismissedIds: dismissedIds ?? this.dismissedIds,
      maintenance: maintenance ?? this.maintenance,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final platformStatusProvider =
    StateNotifierProvider<PlatformStatusController, PlatformStatusState>((ref) {
  final controller = PlatformStatusController(ref.watch(dioProvider));

  ref.listen<AuthState>(
    authControllerProvider,
    (prev, next) {
      if (next.session != null &&
          prev?.session?.accessToken != next.session?.accessToken) {
        controller.refresh();
      } else if (next.session == null && prev?.session != null) {
        controller.clear();
      }
    },
    fireImmediately: true,
  );

  return controller;
});

class PlatformStatusController extends StateNotifier<PlatformStatusState> {
  PlatformStatusController(this._dio) : super(const PlatformStatusState());

  final Dio _dio;

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    try {
      final results = await Future.wait([
        _dio.get<Map<String, dynamic>>('/platform/active-broadcasts'),
        _dio.get<Map<String, dynamic>>('/platform/status'),
      ]);

      final rawBroadcasts = results[0].data?['data'];
      final broadcasts = <PlatformBroadcast>[];
      if (rawBroadcasts is List) {
        for (final entry in rawBroadcasts) {
          if (entry is Map<String, dynamic>) {
            broadcasts.add(PlatformBroadcast.fromJson(entry));
          }
        }
      }

      final rawMaint = results[1].data?['data'];
      final maintenance = rawMaint is Map<String, dynamic>
          ? PlatformMaintenanceState.fromJson(rawMaint)
          : const PlatformMaintenanceState();

      state = state.copyWith(
        broadcasts: broadcasts,
        maintenance: maintenance,
        isLoading: false,
      );
    } on DioException {
      state = state.copyWith(isLoading: false);
    }
  }

  void dismiss(String broadcastId) {
    state = state.copyWith(
      dismissedIds: {...state.dismissedIds, broadcastId},
    );
  }

  void clear() {
    state = const PlatformStatusState();
  }
}

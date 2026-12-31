import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../network/dio_provider.dart';

class FeatureFlagItem {
  const FeatureFlagItem({
    required this.key,
    required this.value,
    required this.type,
    required this.uiGroup,
  });

  final String key;
  final String value;
  final String type;
  final String uiGroup;

  bool get asBool {
    final normalized = value.trim().toLowerCase();
    return normalized == 'true' || normalized == '1' || normalized == 'yes';
  }

  factory FeatureFlagItem.fromJson(Map<String, dynamic> json) {
    return FeatureFlagItem(
      key: (json['settingKey'] ?? json['setting_key'] ?? '').toString().trim(),
      value: (json['settingValue'] ?? json['setting_value'] ?? '').toString(),
      type: (json['settingType'] ?? json['setting_type'] ?? 'BOOLEAN')
          .toString(),
      uiGroup: (json['uiGroup'] ?? json['ui_group'] ?? 'MODULES').toString(),
    );
  }
}

class FeatureFlagsState {
  const FeatureFlagsState({
    this.flags = const {},
    this.items = const [],
    this.isLoading = false,
    this.hasFetched = false,
    this.errorMessage,
  });

  final Map<String, FeatureFlagItem> flags;
  final List<FeatureFlagItem> items;
  final bool isLoading;
  final bool hasFetched;
  final String? errorMessage;

  bool isEnabled(String key, {bool defaultValue = true}) {
    final upper = key.trim().toUpperCase();
    final item = flags[upper];
    if (item == null) return defaultValue;
    return item.asBool;
  }

  FeatureFlagsState copyWith({
    Map<String, FeatureFlagItem>? flags,
    List<FeatureFlagItem>? items,
    bool? isLoading,
    bool? hasFetched,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FeatureFlagsState(
      flags: flags ?? this.flags,
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      hasFetched: hasFetched ?? this.hasFetched,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final featureFlagsProvider =
    StateNotifierProvider<FeatureFlagsController, FeatureFlagsState>((ref) {
  final controller = FeatureFlagsController(ref.watch(dioProvider));

  ref.listen<AuthState>(
    authControllerProvider,
    (prev, next) {
      if (next.session != null &&
          prev?.session?.accessToken != next.session?.accessToken) {
        controller.load();
      } else if (next.session == null && prev?.session != null) {
        controller.clear();
      }
    },
    fireImmediately: true,
  );

  return controller;
});

class FeatureFlagsController extends StateNotifier<FeatureFlagsState> {
  FeatureFlagsController(this._dio) : super(const FeatureFlagsState());

  final Dio _dio;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _dio.get<Map<String, dynamic>>('/feature-flags');
      final rawList = response.data?['data'];
      final items = <FeatureFlagItem>[];
      final map = <String, FeatureFlagItem>{};

      if (rawList is List) {
        for (final entry in rawList) {
          if (entry is Map<String, dynamic>) {
            final item = FeatureFlagItem.fromJson(entry);
            if (item.key.isNotEmpty) {
              items.add(item);
              map[item.key.toUpperCase()] = item;
            }
          }
        }
      }

      state = FeatureFlagsState(
        flags: map,
        items: items,
        hasFetched: true,
      );
    } on DioException catch (err) {
      state = state.copyWith(
        isLoading: false,
        hasFetched: true,
        errorMessage: err.message ?? 'Could not load school feature flags.',
      );
    }
  }

  void clear() {
    state = const FeatureFlagsState();
  }
}

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../network/dio_provider.dart';
import 'dynamic_brand_palette.dart';
import 'tenant_theme.dart';

class ThemeState {
  const ThemeState({
    this.themeMode = ThemeMode.system,
    this.tenantTheme = TenantThemeConfig.empty,
    this.isLoaded = false,
    this.isSaving = false,
    this.saveError,
  });

  final ThemeMode themeMode;
  final TenantThemeConfig tenantTheme;
  final bool isLoaded;
  final bool isSaving;
  final String? saveError;

  ThemeState copyWith({
    ThemeMode? themeMode,
    TenantThemeConfig? tenantTheme,
    bool? isLoaded,
    bool? isSaving,
    String? saveError,
    bool clearError = false,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      tenantTheme: tenantTheme ?? this.tenantTheme,
      isLoaded: isLoaded ?? this.isLoaded,
      isSaving: isSaving ?? this.isSaving,
      saveError: clearError ? null : (saveError ?? this.saveError),
    );
  }
}

final themeControllerProvider =
    StateNotifierProvider<ThemeController, ThemeState>((ref) {
  final controller = ThemeController(ref.watch(dioProvider));

  ref.listen<AuthState>(
    authControllerProvider,
    (prev, next) {
      if (next.session != null &&
          prev?.session?.accessToken != next.session?.accessToken) {
        final summary = next.session!.tenant.theme;
        controller.applyLoginSummary(
          primaryColor: summary.primaryColor,
          accentColor: summary.secondaryColor,
          logoUrl: summary.logoUrl,
        );
        controller.fetchTenantTheme();
      } else if (next.session == null && prev?.session != null) {
        controller.resetTenantTheme();
      }
    },
    fireImmediately: true,
  );

  return controller;
});

class ThemeController extends StateNotifier<ThemeState> {
  ThemeController(this._dio) : super(const ThemeState()) {
    _loadSavedMode();
  }

  final Dio _dio;
  static const String _kThemeModeKey = 'user_theme_mode';
  bool _hasExplicitUserPreference = false;

  Future<void> _loadSavedMode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kThemeModeKey);
    if (saved == null) {
      state = state.copyWith(isLoaded: true);
      return;
    }
    _hasExplicitUserPreference = true;
    final mode = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    state = state.copyWith(themeMode: mode, isLoaded: true);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _hasExplicitUserPreference = true;
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_kThemeModeKey, value);
  }

  void applyLoginSummary({
    required String primaryColor,
    required String accentColor,
    String? logoUrl,
  }) {
    if (primaryColor.trim().isEmpty &&
        accentColor.trim().isEmpty &&
        (logoUrl == null || logoUrl.trim().isEmpty)) {
      return;
    }
    state = state.copyWith(
      tenantTheme: state.tenantTheme.mergeWith(
        TenantThemeConfig(
          primaryColor:
              primaryColor.trim().isEmpty ? null : primaryColor.trim(),
          accentColor: accentColor.trim().isEmpty ? null : accentColor.trim(),
          logoUrl: (logoUrl == null || logoUrl.trim().isEmpty)
              ? null
              : logoUrl.trim(),
        ),
      ),
    );
  }

  Future<void> fetchTenantTheme() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/tenant/theme');
      final body = response.data;
      if (body == null) return;
      final data = body['data'];
      if (data is! Map<String, dynamic>) return;

      final fetched = TenantThemeConfig.fromJson(data);
      final merged = state.tenantTheme.mergeWith(fetched);
      final nextMode = (!_hasExplicitUserPreference && merged.darkMode != null)
          ? (merged.darkMode! ? ThemeMode.dark : ThemeMode.light)
          : state.themeMode;

      state = state.copyWith(
        tenantTheme: merged,
        themeMode: nextMode,
        clearError: true,
      );
    } on DioException {
      // Keep login summary / default brand theme if the school has no theme override yet.
    }
  }

  /// Applies a preset theme and saves it back to the web backend (`PUT /tenant/theme`).
  /// Rolls back to the previous theme on API error.
  Future<bool> applyAndSavePreset(BrandThemePreset preset) {
    final override = TenantThemeConfig(
      primaryColor: preset.primaryColor,
      accentColor: preset.accentColor,
      sidebarColor: preset.sidebarColor,
      headerColor: preset.headerColor,
    );
    return saveTenantThemeOverride(override);
  }

  /// Applies a partial [TenantThemeConfig] override and persists to `PUT /tenant/theme`
  /// so mobile and web stay strictly synchronized.
  Future<bool> saveTenantThemeOverride(TenantThemeConfig override) async {
    final previous = state.tenantTheme;
    final next = previous.mergeWith(override);
    state = state.copyWith(
      tenantTheme: next,
      isSaving: true,
      clearError: true,
    );

    try {
      final isDark = override.darkMode ??
          (state.themeMode == ThemeMode.dark || (previous.darkMode == true));
      await _dio.put<Map<String, dynamic>>(
        '/tenant/theme',
        data: next.toBackendPayload(isDark: isDark),
      );
      state = state.copyWith(isSaving: false, clearError: true);
      return true;
    } on DioException catch (err) {
      state = state.copyWith(
        tenantTheme: previous,
        isSaving: false,
        saveError:
            err.message ?? 'Could not save theme to server. Reverted changes.',
      );
      return false;
    }
  }

  void resetTenantTheme() {
    state = state.copyWith(
      tenantTheme: TenantThemeConfig.empty,
      clearError: true,
    );
  }
}

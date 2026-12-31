import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../network/dio_provider.dart';
import '../utilities/asset_url.dart';

/// Dynamic school identity & address backed by `GET /api/school/profile`
/// (the same open-to-all-authenticated-users endpoint used by Angular's
/// `SchoolBrandingService`).
class SchoolBrandingState {
  const SchoolBrandingState({
    this.logoUrl,
    this.displayName,
    this.primaryColor,
    this.tagline,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.stateRegion,
    this.postalCode,
    this.country,
    this.isLoading = false,
    this.isLoaded = false,
  });

  final String? logoUrl;
  final String? displayName;
  final String? primaryColor;
  final String? tagline;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? stateRegion;
  final String? postalCode;
  final String? country;
  final bool isLoading;
  final bool isLoaded;

  /// Resolves the school's compact single-line address for the app header.
  String get formattedAddress {
    final parts = <String>[
      if (addressLine1?.trim().isNotEmpty == true) addressLine1!.trim(),
      if (city?.trim().isNotEmpty == true) city!.trim(),
      if (stateRegion?.trim().isNotEmpty == true) stateRegion!.trim(),
    ];
    return parts.join(', ');
  }

  /// Resolves full address for profile / school details cards.
  String get fullAddress {
    final parts = <String>[
      if (addressLine1?.trim().isNotEmpty == true) addressLine1!.trim(),
      if (addressLine2?.trim().isNotEmpty == true) addressLine2!.trim(),
      if (city?.trim().isNotEmpty == true) city!.trim(),
      if (stateRegion?.trim().isNotEmpty == true) stateRegion!.trim(),
      if (postalCode?.trim().isNotEmpty == true) postalCode!.trim(),
      if (country?.trim().isNotEmpty == true) country!.trim(),
    ];
    return parts.join(', ');
  }

  /// Computes school initials identically to Angular `SchoolBrandingService`.
  String initialsFor(String fallbackSchoolName) {
    final name = (displayName?.trim().isNotEmpty == true)
        ? displayName!.trim()
        : fallbackSchoolName.trim();
    final parts =
        name.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return 'SE';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  SchoolBrandingState copyWith({
    String? logoUrl,
    String? displayName,
    String? primaryColor,
    String? tagline,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? stateRegion,
    String? postalCode,
    String? country,
    bool? isLoading,
    bool? isLoaded,
  }) {
    return SchoolBrandingState(
      logoUrl: logoUrl ?? this.logoUrl,
      displayName: displayName ?? this.displayName,
      primaryColor: primaryColor ?? this.primaryColor,
      tagline: tagline ?? this.tagline,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      stateRegion: stateRegion ?? this.stateRegion,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

final schoolBrandingProvider =
    StateNotifierProvider<SchoolBrandingController, SchoolBrandingState>((ref) {
  final dio = ref.watch(dioProvider);
  final controller = SchoolBrandingController(dio);

  ref.listen<AuthState>(
    authControllerProvider,
    (prev, next) {
      if (next.session != null &&
          prev?.session?.accessToken != next.session?.accessToken) {
        controller.seedFromSession(
          schoolName: next.session!.tenant.schoolName,
          logoUrl: next.session!.tenant.theme.logoUrl,
          primaryColor: next.session!.tenant.theme.primaryColor,
        );
        controller.refresh();
      } else if (next.session == null && prev?.session != null) {
        controller.clear();
      }
    },
    fireImmediately: true,
  );

  return controller;
});

class SchoolBrandingController extends StateNotifier<SchoolBrandingState> {
  SchoolBrandingController(this._dio) : super(const SchoolBrandingState());

  final Dio _dio;

  static String? _clean(dynamic value) {
    final s = value?.toString().trim() ?? '';
    return s.isEmpty ? null : s;
  }

  void seedFromSession({
    required String schoolName,
    String? logoUrl,
    String? primaryColor,
  }) {
    state = state.copyWith(
      displayName: _clean(schoolName),
      logoUrl: resolveAssetUrl(logoUrl, _dio.options.baseUrl),
      primaryColor: _clean(primaryColor),
    );
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await _dio.get<Map<String, dynamic>>('/school/profile');
      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) {
        state = state.copyWith(isLoading: false, isLoaded: true);
        return;
      }

      final rawLogo = _clean(data['logoUrl'] ?? data['LogoUrl']);
      final resolvedLogo = resolveAssetUrl(rawLogo, _dio.options.baseUrl);

      state = SchoolBrandingState(
        logoUrl: resolvedLogo ?? state.logoUrl,
        displayName:
            _clean(data['displayName'] ?? data['DisplayName']) ??
                state.displayName,
        primaryColor:
            _clean(data['primaryColor'] ?? data['PrimaryColor']) ??
                state.primaryColor,
        tagline: _clean(data['tagline'] ?? data['Tagline']),
        addressLine1: _clean(data['addressLine1'] ?? data['AddressLine1']),
        addressLine2: _clean(data['addressLine2'] ?? data['AddressLine2']),
        city: _clean(data['city'] ?? data['City']),
        stateRegion: _clean(data['stateRegion'] ?? data['StateRegion']),
        postalCode: _clean(data['postalCode'] ?? data['PostalCode']),
        country: _clean(data['country'] ?? data['Country']),
        isLoading: false,
        isLoaded: true,
      );
    } on DioException {
      state = state.copyWith(isLoading: false, isLoaded: true);
    }
  }

  void clear() {
    state = const SchoolBrandingState();
  }
}

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shama_eduerp_mobile/core/update/app_update_manifest.dart';
import 'package:shama_eduerp_mobile/core/update/app_update_service.dart';

class MockDio extends Mock implements Dio {}

void main() {
  AndroidUpdateInfo buildInfo({
    int latestBuildNumber = 5,
    int minSupportedBuildNumber = 2,
    int rolloutPercentage = 100,
    UpdateDistributionMode mode = UpdateDistributionMode.directApk,
  }) {
    return AndroidUpdateInfo(
      latestVersion: '1.0.5',
      latestBuildNumber: latestBuildNumber,
      minSupportedBuildNumber: minSupportedBuildNumber,
      distributionMode: mode,
      downloadUrl: 'https://downloads.shamaeduerp.com/app-1.0.5-b5.apk',
      playStoreUrl:
          'https://play.google.com/store/apps/details?id=com.shamaeduerp.mobile',
      sha256: 'abc123',
      fileSizeBytes: 24000000,
      releaseNotes: 'Performance improvements',
      rolloutPercentage: rolloutPercentage,
    );
  }

  group('AppUpdateManifest.fromJson', () {
    test('parses schemaVersion 1 platform-aware manifest', () {
      final manifest = AppUpdateManifest.fromJson({
        'schemaVersion': 1,
        'updatedAt': '2026-12-31T06:00:00Z',
        'android': {
          'latestVersion': '1.0.1',
          'latestBuildNumber': 2,
          'minSupportedBuildNumber': 1,
          'distributionMode': 'play_store',
          'downloadUrl': 'https://downloads.shamaeduerp.com/a.apk',
          'playStoreUrl': 'https://play.google.com/store/apps/details?id=x',
          'sha256': 'deadbeef',
          'fileSizeBytes': 12345,
          'releaseNotes': 'Bug fixes',
          'rolloutPercentage': 50,
        },
      });

      expect(manifest.schemaVersion, 1);
      expect(manifest.android, isNotNull);
      expect(manifest.android!.latestBuildNumber, 2);
      expect(
        manifest.android!.distributionMode,
        UpdateDistributionMode.playStore,
      );
      expect(manifest.android!.sha256, 'deadbeef');
      expect(manifest.android!.rolloutPercentage, 50);
    });
  });

  group('AppUpdateService.evaluateAndroidUpdate', () {
    test('returns upToDate when current build matches latest', () {
      final result = AppUpdateService.evaluateAndroidUpdate(
        currentBuildNumber: 5,
        info: buildInfo(),
      );
      expect(result.status, UpdateStatus.upToDate);
    });

    test('returns optionalUpdate when between min and latest', () {
      final result = AppUpdateService.evaluateAndroidUpdate(
        currentBuildNumber: 3,
        info: buildInfo(),
      );
      expect(result.status, UpdateStatus.optionalUpdate);
      expect(result.info?.latestVersion, '1.0.5');
    });

    test('returns forcedUpdate when below minSupportedBuildNumber', () {
      final result = AppUpdateService.evaluateAndroidUpdate(
        currentBuildNumber: 1,
        info: buildInfo(minSupportedBuildNumber: 2),
      );
      expect(result.status, UpdateStatus.forcedUpdate);
    });

    test('respects rolloutPercentage=0 for optional updates', () {
      final result = AppUpdateService.evaluateAndroidUpdate(
        currentBuildNumber: 3,
        info: buildInfo(rolloutPercentage: 0),
        rolloutSeed: 'school-123',
      );
      expect(result.status, UpdateStatus.upToDate);
    });

    test('fails open to forcedUpdate even when rolloutPercentage=0', () {
      final result = AppUpdateService.evaluateAndroidUpdate(
        currentBuildNumber: 1,
        info: buildInfo(minSupportedBuildNumber: 2, rolloutPercentage: 0),
        rolloutSeed: 'school-123',
      );
      expect(result.status, UpdateStatus.forcedUpdate);
    });
  });

  group('AppUpdateService.checkForAndroidUpdate', () {
    test('fails open when network throws', () async {
      final mockDio = MockDio();
      when(
        () => mockDio.get<Object?>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenThrow(
        DioException(requestOptions: RequestOptions(path: '/app-version')),
      );

      final service = AppUpdateService(dio: mockDio);
      final result = await service.checkForAndroidUpdate(currentBuildNumber: 1);
      expect(result.status, UpdateStatus.upToDate);
    });

    test(
      'parses raw JSON string response (application/octet-stream from GitHub)',
      () async {
        final mockDio = MockDio();
        when(
          () => mockDio.get<Object?>(
            any(),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<Object?>(
            requestOptions: RequestOptions(path: '/version.json'),
            data: '''
{
  "schemaVersion": 1,
  "updatedAt": "2026-12-31T10:59:44Z",
  "android": {
    "latestVersion": "1.0.4",
    "latestBuildNumber": 5,
    "minSupportedBuildNumber": 1,
    "distributionMode": "direct_apk",
    "downloadUrl": "https://github.com/ashif58/shama-eduerp-mobile-releases/releases/download/v1.0.4-b5/shama-eduerp-1.0.4-b5.apk",
    "playStoreUrl": "https://play.google.com/store/apps/details?id=com.shamaeduerp.mobile",
    "sha256": "abc123",
    "fileSizeBytes": 82692447,
    "releaseNotes": "Bug fixes",
    "rolloutPercentage": 100
  }
}''',
          ),
        );

        final service = AppUpdateService(dio: mockDio);
        final result = await service.checkForAndroidUpdate(
          currentBuildNumber: 3,
        );
        expect(result.status, UpdateStatus.optionalUpdate);
        expect(result.info?.latestVersion, '1.0.4');
        expect(result.info?.latestBuildNumber, 5);
      },
    );
  });
}

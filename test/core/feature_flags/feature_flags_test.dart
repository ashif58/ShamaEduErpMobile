import 'package:flutter_test/flutter_test.dart';
import 'package:shama_eduerp_mobile/core/feature_flags/feature_flag_service.dart';

void main() {
  group('FeatureFlagsState', () {
    test('evaluates enabled/disabled flags case-insensitively with default',
        () {
      final onItem = FeatureFlagItem.fromJson({
        'settingKey': 'ENABLE_FEES',
        'settingValue': 'true',
        'settingType': 'BOOLEAN',
        'uiGroup': 'MODULES',
      });
      final offItem = FeatureFlagItem.fromJson({
        'setting_key': 'enable_attendance',
        'setting_value': 'false',
        'setting_type': 'BOOLEAN',
        'ui_group': 'MODULES',
      });

      final state = FeatureFlagsState(
        items: [onItem, offItem],
        flags: {
          onItem.key.toUpperCase(): onItem,
          offItem.key.toUpperCase(): offItem,
        },
        hasFetched: true,
      );

      expect(state.isEnabled('enable_fees'), isTrue);
      expect(state.isEnabled('ENABLE_ATTENDANCE'), isFalse);
      expect(state.isEnabled('UNKNOWN_FLAG', defaultValue: true), isTrue);
      expect(state.isEnabled('UNKNOWN_FLAG', defaultValue: false), isFalse);
    });
  });
}

import 'package:flutter/material.dart';

/// Deterministic color tokens for a subject slot, matching the web
/// Master Timetable's 8-color pastel palette in both light and dark modes.
class SubjectColorTokens {
  const SubjectColorTokens({
    required this.background,
    required this.border,
    required this.title,
    required this.subtitle,
  });

  final Color background;
  final Color border;
  final Color title;
  final Color subtitle;
}

class SubjectColorPalette {
  const SubjectColorPalette._();

  // Order mirrors web `SUBJECT_COLORS`:
  // blue, emerald, purple, orange, pink, teal, yellow, red
  static const List<SubjectColorTokens> _light = [
    SubjectColorTokens(
      background: Color(0xFFDBEAFE), // blue-100
      border: Color(0xFF93C5FD), // blue-300
      title: Color(0xFF1E40AF), // blue-800
      subtitle: Color(0xFF1D4ED8), // blue-700
    ),
    SubjectColorTokens(
      background: Color(0xFFD1FAE5), // emerald-100
      border: Color(0xFF6EE7B7), // emerald-300
      title: Color(0xFF065F46), // emerald-800
      subtitle: Color(0xFF047857), // emerald-700
    ),
    SubjectColorTokens(
      background: Color(0xFFF3E8FF), // purple-100
      border: Color(0xFFD8B4FE), // purple-300
      title: Color(0xFF6B21A8), // purple-800
      subtitle: Color(0xFF7E22CE), // purple-700
    ),
    SubjectColorTokens(
      background: Color(0xFFFFEDD5), // orange-100
      border: Color(0xFFFDBA74), // orange-300
      title: Color(0xFF9A3412), // orange-800
      subtitle: Color(0xFFC2410C), // orange-700
    ),
    SubjectColorTokens(
      background: Color(0xFFFCE7F3), // pink-100
      border: Color(0xFFF9A8D4), // pink-300
      title: Color(0xFF9D174D), // pink-800
      subtitle: Color(0xFFBE185D), // pink-700
    ),
    SubjectColorTokens(
      background: Color(0xFFCCFBF1), // teal-100
      border: Color(0xFF5EEAD4), // teal-300
      title: Color(0xFF115E59), // teal-800
      subtitle: Color(0xFF0F766E), // teal-700
    ),
    SubjectColorTokens(
      background: Color(0xFFFEF9C3), // yellow-100
      border: Color(0xFFFDE047), // yellow-300
      title: Color(0xFF854D0E), // yellow-800
      subtitle: Color(0xFFA16207), // yellow-700
    ),
    SubjectColorTokens(
      background: Color(0xFFFEE2E2), // red-100
      border: Color(0xFFFCA5A5), // red-300
      title: Color(0xFF991B1B), // red-800
      subtitle: Color(0xFFB91C1C), // red-700
    ),
  ];

  static const List<SubjectColorTokens> _dark = [
    SubjectColorTokens(
      background: Color(0xFF172554),
      border: Color(0xFF1D4ED8),
      title: Color(0xFFBFDBFE),
      subtitle: Color(0xFF93C5FD),
    ),
    SubjectColorTokens(
      background: Color(0xFF064E3B),
      border: Color(0xFF047857),
      title: Color(0xFFA7F3D0),
      subtitle: Color(0xFF6EE7B7),
    ),
    SubjectColorTokens(
      background: Color(0xFF3B0764),
      border: Color(0xFF7E22CE),
      title: Color(0xFFE9D5FF),
      subtitle: Color(0xFFD8B4FE),
    ),
    SubjectColorTokens(
      background: Color(0xFF431407),
      border: Color(0xFFC2410C),
      title: Color(0xFFFED7AA),
      subtitle: Color(0xFFFDBA74),
    ),
    SubjectColorTokens(
      background: Color(0xFF500724),
      border: Color(0xFFBE185D),
      title: Color(0xFFFBCFE8),
      subtitle: Color(0xFFF9A8D4),
    ),
    SubjectColorTokens(
      background: Color(0xFF042F2E),
      border: Color(0xFF0F766E),
      title: Color(0xFF99F6E4),
      subtitle: Color(0xFF5EEAD4),
    ),
    SubjectColorTokens(
      background: Color(0xFF422006),
      border: Color(0xFFA16207),
      title: Color(0xFFFEF08A),
      subtitle: Color(0xFFFDE047),
    ),
    SubjectColorTokens(
      background: Color(0xFF450A0A),
      border: Color(0xFFB91C1C),
      title: Color(0xFFFECACA),
      subtitle: Color(0xFFFCA5A5),
    ),
  ];

  /// Builds a stable subject→index map matching the order subjects appear in
  /// the current timetable so colors stay identical across Week & Day views.
  static Map<String, int> buildIndexMap(
      Iterable<({int? id, String name})> keys) {
    final map = <String, int>{};
    var next = 0;
    for (final k in keys) {
      final token = _keyToken(k.id, k.name);
      if (!map.containsKey(token)) {
        map[token] = next++;
      }
    }
    return map;
  }

  static SubjectColorTokens forSubject({
    required int? subjectId,
    required String subjectName,
    required Map<String, int> indexMap,
    required Brightness brightness,
  }) {
    final palette = brightness == Brightness.dark ? _dark : _light;
    final token = _keyToken(subjectId, subjectName);
    final idx = indexMap[token] ??
        (subjectId != null
            ? subjectId.abs()
            : subjectName.toLowerCase().hashCode.abs());
    return palette[idx % palette.length];
  }

  static SubjectColorTokens breakTokens(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const SubjectColorTokens(
        background: Color(0xFF2B1F0A),
        border: Color(0xFF92400E),
        title: Color(0xFFFCD34D),
        subtitle: Color(0xFFFBBF24),
      );
    }
    return const SubjectColorTokens(
      background: Color(0xFFFFFBEB), // amber-50
      border: Color(0xFFFCD34D), // amber-300
      title: Color(0xFF92400E), // amber-800
      subtitle: Color(0xFFB45309), // amber-700
    );
  }

  static String _keyToken(int? id, String name) =>
      id != null ? 'id:$id' : 'name:${name.trim().toLowerCase()}';
}

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../domain/notice_models.dart';

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  return NoticeRepository(ref.watch(dioProvider));
});

final noticesProvider = FutureProvider<List<NoticeItem>>((ref) async {
  final token = ref.watch(
    authControllerProvider.select((s) => s.session?.accessToken),
  );
  if (token == null || token.isEmpty) return const [];
  return ref.watch(noticeRepositoryProvider).fetchNotices();
});

class NoticeRepository {
  NoticeRepository(this._dio);

  final Dio _dio;

  Future<List<NoticeItem>> fetchNotices({int? classId, int? sectionId}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Communication/notices',
        queryParameters: {
          if (classId != null) 'classId': classId,
          if (sectionId != null) 'sectionId': sectionId,
        },
      );
      final data = response.data?['data'];
      final items = <NoticeItem>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(NoticeItem.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }
}

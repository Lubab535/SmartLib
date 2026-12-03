import 'package:dio/dio.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/network/api_page.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/notifications/data/models/notification_model.dart';

class NotificationRepository {
  const NotificationRepository(this._client);

  final DioClient _client;

  Future<ApiPage<NotificationModel>> getNotifications({required int page}) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/notifications',
        queryParameters: {'page': page},
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Daftar notifikasi dari server tidak valid.');
      }
      return ApiPage<NotificationModel>.fromJson(
        data,
        NotificationModel.fromJson,
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> markRead(int id) async {
    try {
      await _client.dio.patch<void>('/notifications/$id/read');
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

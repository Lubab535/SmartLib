import 'package:dio/dio.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/dashboard/data/models/dashboard_model.dart';

class DashboardRepository {
  const DashboardRepository(this._client);

  final DioClient _client;

  Future<DashboardModel> getDashboard() async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>('/dashboard');
      final data = response.data?['data'];
      if (data is! Map) {
        throw const FormatException('Ringkasan dashboard dari server tidak valid.');
      }
      return DashboardModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

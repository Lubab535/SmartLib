import 'package:dio/dio.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/admin/shared/data/models/admin_category_model.dart';

class AdminCategoryRepository {
  const AdminCategoryRepository(this._client);

  final DioClient _client;

  Future<List<AdminCategoryModel>> getCategories() async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>('/categories');
      final data = response.data?['data'];
      if (data is! List) {
        throw const FormatException('Daftar kategori dari server tidak valid.');
      }
      return data.map((category) {
        if (category is! Map) {
          throw const FormatException('Data kategori dari server tidak valid.');
        }
        return AdminCategoryModel.fromJson(
          Map<String, dynamic>.from(category),
        );
      }).toList();
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> save({
    int? id,
    required String name,
    required String description,
  }) async {
    try {
      final data = {
        'name': name,
        'description': description.isEmpty ? null : description,
      };
      if (id == null) {
        await _client.dio.post<void>('/categories', data: data);
      } else {
        await _client.dio.put<void>('/categories/$id', data: data);
      }
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> delete(int id) async {
    try {
      await _client.dio.delete<void>('/categories/$id');
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

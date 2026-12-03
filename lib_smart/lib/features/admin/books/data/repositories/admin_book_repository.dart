import 'package:dio/dio.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/network/api_page.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/admin/books/data/models/admin_book_model.dart';

class AdminBookRepository {
  const AdminBookRepository(this._client);

  final DioClient _client;

  Future<ApiPage<AdminBookModel>> getBooks({required int page}) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/items',
        queryParameters: {'page': page, 'per_page': 20},
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Daftar buku dari server tidak valid.');
      }
      return ApiPage<AdminBookModel>.fromJson(data, AdminBookModel.fromJson);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> create({
    required Map<String, dynamic> fields,
    String? coverPath,
  }) async {
    try {
      await _client.dio.post<void>(
        '/items',
        data: await _formData(fields, coverPath),
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> update({
    required int id,
    required Map<String, dynamic> fields,
    String? coverPath,
  }) async {
    try {
      final data = await _formData(fields, coverPath);
      data.fields.add(const MapEntry('_method', 'PUT'));
      await _client.dio.post<void>('/items/$id', data: data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> delete(int id) async {
    try {
      await _client.dio.delete<void>('/items/$id');
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<FormData> _formData(
    Map<String, dynamic> fields,
    String? coverPath,
  ) async {
    final data = FormData.fromMap(fields);
    if (coverPath != null) {
      final filename = coverPath.split(RegExp(r'[/\\]')).last;
      data.files.add(
        MapEntry(
          'cover',
          await MultipartFile.fromFile(coverPath, filename: filename),
        ),
      );
    }
    return data;
  }
}

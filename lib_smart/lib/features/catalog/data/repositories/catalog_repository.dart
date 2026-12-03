import 'package:dio/dio.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/network/api_page.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/catalog/data/models/category_model.dart';
import 'package:lib_smart/features/catalog/data/models/item_model.dart';

class CatalogRepository {
  const CatalogRepository(this._client);

  final DioClient _client;

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/categories',
      );
      final data = response.data?['data'];
      if (data is! List) {
        throw const FormatException('Daftar kategori dari server tidak valid.');
      }
      return data.map((item) {
        if (item is! Map) {
          throw const FormatException('Data kategori dari server tidak valid.');
        }
        return CategoryModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<ApiPage<ItemModel>> getItems({
    required int page,
    String? search,
    int? categoryId,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/items',
        queryParameters: {
          'page': page,
          'per_page': 15,
          if (search case final value? when value.isNotEmpty) 'search': value,
          'category_id': ?categoryId,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Daftar buku dari server tidak valid.');
      }
      return ApiPage<ItemModel>.fromJson(data, ItemModel.fromJson);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<ItemModel> getItem(int id) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/items/$id',
      );
      final data = response.data?['data'];
      if (data is! Map) {
        throw const FormatException('Detail buku dari server tidak valid.');
      }
      return ItemModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

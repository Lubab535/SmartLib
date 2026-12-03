import 'package:dio/dio.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/network/api_page.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/admin/loan_requests/data/models/admin_transaction_model.dart';

class AdminTransactionRepository {
  const AdminTransactionRepository(this._client);

  final DioClient _client;

  Future<ApiPage<AdminTransactionModel>> getTransactions({
    required int page,
    String? status,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/transactions',
        queryParameters: {'page': page, 'per_page': 20, 'status': ?status},
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Daftar transaksi dari server tidak valid.');
      }
      return ApiPage<AdminTransactionModel>.fromJson(
        data,
        AdminTransactionModel.fromJson,
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> approve(int id) async {
    try {
      await _client.dio.patch<void>('/transactions/$id/approve');
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> reject(int id) async {
    try {
      await _client.dio.patch<void>('/transactions/$id/reject');
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<AdminTransactionModel> recordReturn({
    required int transactionId,
    required Map<int, String> conditions,
  }) async {
    try {
      final response = await _client.dio.patch<Map<String, dynamic>>(
        '/transactions/$transactionId/return',
        data: {
          'items': conditions.entries
              .map(
                (entry) => {
                  'item_id': entry.key,
                  'return_condition': entry.value,
                },
              )
              .toList(),
        },
      );
      final data = response.data?['data'];
      if (data is! Map) {
        throw const FormatException('Hasil pengembalian dari server tidak valid.');
      }
      return AdminTransactionModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

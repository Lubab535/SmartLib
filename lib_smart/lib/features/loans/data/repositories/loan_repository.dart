import 'package:dio/dio.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/network/api_page.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';

class LoanRepository {
  const LoanRepository(this._client);

  final DioClient _client;

  Future<ApiPage<LoanModel>> getLoans({required int page, String? status}) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/transactions',
        queryParameters: {
          'page': page,
          'per_page': 15,
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Daftar peminjaman dari server tidak valid.');
      }
      return ApiPage<LoanModel>.fromJson(data, LoanModel.fromJson);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<LoanModel> getLoan(int id) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>('/transactions/$id');
      final data = response.data?['data'];
      if (data is! Map) {
        throw const FormatException('Detail transaksi dari server tidak valid.');
      }
      return LoanModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> requestLoan({
    required int itemId,
    required int quantity,
    required DateTime dueDate,
  }) async {
    try {
      await _client.dio.post<void>(
        '/transactions',
        data: {
          'due_date': dueDate.toIso8601String().substring(0, 10),
          'items': [
            {'item_id': itemId, 'quantity': quantity},
          ],
        },
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

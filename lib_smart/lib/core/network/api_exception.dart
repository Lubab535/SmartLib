import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> errors;

  factory ApiException.fromDioException(DioException exception) {
    final responseData = exception.response?.data;
    final body = responseData is Map
        ? Map<String, dynamic>.from(responseData)
        : const <String, dynamic>{};
    final rawErrors = body['errors'];
    final errors = <String, List<String>>{};

    if (rawErrors is Map) {
      for (final entry in rawErrors.entries) {
        final value = entry.value;
        if (value is List) {
          errors[entry.key.toString()] = value
              .map((error) => error.toString())
              .toList();
        }
      }
    }

    final responseMessage = body['message'];
    final message = responseMessage is String && responseMessage.isNotEmpty
        ? responseMessage
        : exception.response == null
        ? 'Tidak dapat terhubung ke server.'
        : 'Terjadi kesalahan saat memproses permintaan.';

    return ApiException(
      message: message,
      statusCode: exception.response?.statusCode,
      errors: errors,
    );
  }

  @override
  String toString() => message;
}

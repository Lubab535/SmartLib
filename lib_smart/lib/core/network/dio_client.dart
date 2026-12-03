import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/config/api_config.dart';
import 'package:lib_smart/core/storage/token_storage.dart';

class DioClient {
  DioClient(this._tokenStorage)
    : dio = Dio(
        BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {'Accept': 'application/json'},
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['skipAuth'] != true) {
            final token = await _tokenStorage.readToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final shouldExpireSession =
              error.response?.statusCode == 401 &&
              error.requestOptions.extra['skipUnauthorizedHandler'] != true;

          if (shouldExpireSession) {
            await _tokenStorage.deleteToken();
            if (!_unauthorizedController.isClosed) {
              _unauthorizedController.add(null);
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  final TokenStorage _tokenStorage;
  final Dio dio;
  final StreamController<void> _unauthorizedController =
      StreamController<void>.broadcast();

  Stream<void> get unauthorizedEvents => _unauthorizedController.stream;

  void dispose() {
    dio.close(force: true);
    unawaited(_unauthorizedController.close());
  }
}

final dioClientProvider = Provider<DioClient>((ref) {
  final client = DioClient(ref.watch(tokenStorageProvider));
  ref.onDispose(client.dispose);
  return client;
});

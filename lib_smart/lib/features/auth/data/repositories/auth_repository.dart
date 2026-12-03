import 'package:dio/dio.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/core/storage/token_storage.dart';
import 'package:lib_smart/features/auth/data/models/user_model.dart';

class AuthRepository {
  const AuthRepository(this._dioClient, this._tokenStorage);

  final DioClient _dioClient;
  final TokenStorage _tokenStorage;

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.dio.post<Map<String, dynamic>>(
        '/login',
        data: {'email': email, 'password': password},
        options: Options(
          extra: {'skipAuth': true, 'skipUnauthorizedHandler': true},
        ),
      );
      return await _saveAuthResponse(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _dioClient.dio.post<Map<String, dynamic>>(
        '/register',
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
        options: Options(
          extra: {'skipAuth': true, 'skipUnauthorizedHandler': true},
        ),
      );
      return await _saveAuthResponse(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<UserModel> currentUser() async {
    try {
      final response = await _dioClient.dio.get<Map<String, dynamic>>('/user');
      final data = response.data;
      if (data == null) {
        throw const ApiException(message: 'Data pengguna tidak ditemukan.');
      }
      return UserModel.fromJson(data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> logout() async {
    try {
      await _dioClient.dio.post<void>('/logout');
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } finally {
      await _tokenStorage.deleteToken();
    }
  }

  Future<UserModel> _saveAuthResponse(Map<String, dynamic>? response) async {
    final data = response?['data'];
    if (data is! Map) {
      throw const ApiException(message: 'Respons autentikasi tidak valid.');
    }

    final token = data['token'];
    final userData = data['user'];
    if (token is! String || token.isEmpty || userData is! Map) {
      throw const ApiException(message: 'Respons autentikasi tidak lengkap.');
    }

    final user = UserModel.fromJson(Map<String, dynamic>.from(userData));
    await _tokenStorage.saveToken(token);
    return user;
  }
}

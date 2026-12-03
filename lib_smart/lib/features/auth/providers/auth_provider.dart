import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/core/storage/token_storage.dart';
import 'package:lib_smart/features/auth/data/models/user_model.dart';
import 'package:lib_smart/features/auth/data/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(dioClientProvider),
    ref.watch(tokenStorageProvider),
  );
});

final authProvider = AsyncNotifierProvider<AuthNotifier, UserModel?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<UserModel?> {
  StreamSubscription<void>? _unauthorizedSubscription;

  @override
  Future<UserModel?> build() async {
    final tokenStorage = ref.watch(tokenStorageProvider);
    final repository = ref.watch(authRepositoryProvider);
    final dioClient = ref.watch(dioClientProvider);

    final previousSubscription = _unauthorizedSubscription;
    if (previousSubscription != null) {
      unawaited(previousSubscription.cancel());
    }
    _unauthorizedSubscription = dioClient.unauthorizedEvents.listen((_) {
      state = const AsyncData(null);
    });
    ref.onDispose(() {
      final subscription = _unauthorizedSubscription;
      if (subscription != null) {
        unawaited(subscription.cancel());
      }
    });

    final token = await tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      return await repository.currentUser();
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        return null;
      }
      rethrow;
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<UserModel?>(
      () => ref
          .read(authRepositoryProvider)
          .login(email: email, password: password),
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<UserModel?>(
      () => ref
          .read(authRepositoryProvider)
          .register(
            name: name,
            email: email,
            phone: phone,
            password: password,
            passwordConfirmation: passwordConfirmation,
          ),
    );
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<UserModel?>(() async {
      await ref.read(authRepositoryProvider).logout();
      return null;
    });
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../../core/api_client.dart';
import '../repositories/auth_repository.dart';

final secureStorageProvider = Provider((ref) => const FlutterSecureStorage());
final dioProvider = Provider((ref) => Dio());

final apiClientProvider = Provider((ref) {
  return ApiClient(ref.watch(dioProvider), ref.watch(secureStorageProvider));
});

final authRepositoryProvider = Provider((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

enum AuthState { initial, unauthenticated, authenticated, loading, error }

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final FlutterSecureStorage _storage;
  String? errorMessage;

  AuthNotifier(this._repository, this._storage) : super(AuthState.initial) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = AuthState.loading;
    final token = await _storage.read(key: 'refreshToken');
    if (token != null) {
      state = AuthState.authenticated;
    } else {
      state = AuthState.unauthenticated;
    }
  }

  Future<void> login(String email, String password) async {
    state = AuthState.loading;
    try {
      final tokens = await _repository.login(email, password);
      await _storage.write(key: 'accessToken', value: tokens['accessToken']);
      await _storage.write(key: 'refreshToken', value: tokens['refreshToken']);
      state = AuthState.authenticated;
    } catch (e) {
      errorMessage = e is DioException ? 'Invalid credentials' : 'An error occurred';
      state = AuthState.error;
    }
  }

  Future<void> register(String email, String password) async {
    state = AuthState.loading;
    try {
      await _repository.register(email, password);
      await login(email, password);
    } catch (e) {
      errorMessage = e is DioException ? 'Email might be taken' : 'An error occurred';
      state = AuthState.error;
    }
  }

  Future<void> logout() async {
    state = AuthState.loading;
    try {
      await _repository.logout();
    } catch (_) {
      // Ignore network errors on logout
    } finally {
      await _storage.deleteAll();
      state = AuthState.unauthenticated;
    }
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(secureStorageProvider),
  );
});

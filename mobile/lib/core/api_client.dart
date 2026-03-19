import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  final Dio dio;
  final FlutterSecureStorage _storage;
  
  // Use 10.0.2.2 for Android emulator to access localhost, or IP for physical device.
  static const String baseUrl = 'http://10.0.2.2:3000';

  ApiClient(this.dio, this._storage) {
    dio.options.baseUrl = baseUrl;
    dio.options.receiveTimeout = const Duration(seconds: 15);
    dio.options.connectTimeout = const Duration(seconds: 15);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final accessToken = await _storage.read(key: 'accessToken');
          if (accessToken != null) {
            options.headers['Authorization'] = 'Bearer $accessToken';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            // Attempt to refresh token
            final refreshToken = await _storage.read(key: 'refreshToken');
            if (refreshToken != null) {
              try {
                final refreshDio = Dio(BaseOptions(baseUrl: baseUrl));
                final response = await refreshDio.post('/auth/refresh', data: {
                  'refreshToken': refreshToken,
                });

                if (response.statusCode == 200) {
                  final newAccess = response.data['accessToken'];
                  final newRefresh = response.data['refreshToken'];

                  await _storage.write(key: 'accessToken', value: newAccess);
                  await _storage.write(key: 'refreshToken', value: newRefresh);

                  final opts = Options(
                    method: e.requestOptions.method,
                    headers: e.requestOptions.headers,
                  );
                  opts.headers?['Authorization'] = 'Bearer $newAccess';
                  
                  final retryResponse = await dio.request(
                    e.requestOptions.path,
                    options: opts,
                    data: e.requestOptions.data,
                    queryParameters: e.requestOptions.queryParameters,
                  );

                  return handler.resolve(retryResponse);
                }
              } catch (_) {
                await _storage.deleteAll();
              }
            } else {
              await _storage.deleteAll();
            }
          }
          return handler.next(e);
        },
      ),
    );
  }
}

// client/lib/core/network/dio_provider.dart
import 'package:client/core/network/api_config.dart';
import 'package:client/core/storage/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(baseUrl: apiUrl));

  // An interceptor runs before every request.
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenStorage.get();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options); // carry on with the request
      },
    ),
  );
  return dio;
});
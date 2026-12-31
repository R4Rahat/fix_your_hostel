import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/core/network/dio_provider.dart';
import 'package:client/core/storage/user_storage.dart';

class AccountException implements Exception {
  AccountException(this.message);
  final String message;
}

class AccountRepository {
  AccountRepository(this._dio);
  final Dio _dio;

  Future<void> updateProfile(Map<String, String> data) async {
    final res = await _patch('/users/me', data);
    await UserStorage.saveUser(res.data['user'] as Map<String, dynamic>);
  }

  Future<void> changePassword(String current, String next) => _patch(
    '/users/me/password',
    {'currentPassword': current, 'newPassword': next},
  );

  Future<Response> _patch(String path, Map<String, String> data) async {
    try {
      return await _dio.patch(path, data: data);
    } on DioException catch (e) {
      final body = e.response?.data;
      throw AccountException(
        body is Map ? body['message'].toString() : 'Could not reach the server',
      );
    }
  }
}

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepository(ref.watch(dioProvider)),
);

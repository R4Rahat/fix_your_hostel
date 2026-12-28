import 'package:client/core/network/dio_provider.dart';
import 'package:client/core/storage/token_storage.dart';
import 'package:client/core/storage/user_storage.dart';
import 'package:client/features/auth/domain/user.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthException implements Exception {
  AuthException(this.message, {this.notApproved = false});
  final String message;
  final bool notApproved;
}

class AuthRepository {
  AuthRepository(this._dio);
  final Dio _dio;

  Future<User> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      final user = User.fromJson(response.data['user']);
      await TokenStorage.save(response.data['token']);
      await UserStorage.saveUser(user.toJson());
      return user;
    } on DioException catch (e) {
      throw AuthException(
        e.response?.data?['message'] ?? 'Could not reach the server',
        notApproved: e.response?.statusCode == 403,
      );
    }
  }

  Future<void> register(
    String name,
    String email,
    String phone,
    String password,
    String rollNo,
    String block,
    String roomNo,
  ) async {
    try {
      await _dio.post(
        '/auth/register',
        data: {
          'name': name,
          'email':email,
          'phone':phone,
          'password': password,
          'rollNo': rollNo,
          'hostelBlock': block,
          'roomNumber': roomNo,
        },
      );
    } on DioException catch (e) {
      throw AuthException(
        e.response?.data?['message'] ?? 'Could not reach the server',
      );
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);

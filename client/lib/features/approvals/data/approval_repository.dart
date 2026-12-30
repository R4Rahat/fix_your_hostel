import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/core/network/dio_provider.dart';
import 'package:client/features/approvals/domain/pending_user.dart';

class ApprovalException implements Exception {
  ApprovalException(this.message);
  final String message;
}

class ApprovalRepository {
  ApprovalRepository(this._dio);
  final Dio _dio;

  Future<List<PendingUser>> getPendingUsers() async {
    final res = await _run(() => _dio.get('/users/users'));
    return (res.data['data'] as List)
        .where((json) => json['isApproved'] == false)
        .map((json) => PendingUser.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> approve(String id) => _run(() => _dio.patch('/users/approve/$id'));

  Future<void> reject(String id) => _run(() => _dio.delete('/users/user/$id'));

  Future<Response> _run(Future<Response> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      final data = e.response?.data;
      throw ApprovalException(
        data is Map ? data['message'].toString() : 'Could not reach the server',
      );
    }
  }
}

final approvalRepositoryProvider = Provider<ApprovalRepository>(
  (ref) => ApprovalRepository(ref.watch(dioProvider)),
);
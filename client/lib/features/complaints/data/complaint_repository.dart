import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/core/network/dio_provider.dart';
import 'package:client/features/complaints/domain/complaint.dart';

class ComplaintException implements Exception {
  ComplaintException(this.message);
  final String message;
}

class ComplaintRepository {
  ComplaintRepository(this._dio);
  final Dio _dio;

  Future<List<Complaint>> getComplaints({String? type, String? status}) async {
    try {
      final response = await _dio.get(
        '/issue/getIssues',
        queryParameters: {
          if (type != null) 'type': type,
          if (status != null) 'status': status,
        },
      );
      return (response.data as List)
          .map((json) => Complaint.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      final data = e.response?.data;
      throw ComplaintException(
        data is Map ? data['message'].toString() : 'Could not reach the server',
      );
    }
  }
}

final complaintRepositoryProvider = Provider<ComplaintRepository>(
  (ref) => ComplaintRepository(ref.watch(dioProvider)),
);

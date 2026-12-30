import 'dart:io';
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

  Future<void> createComplaint({
    required String title,
    required String description,
    required String type, // 'public' or 'private'
    String? category,
    File? image,
  }) async {
    try {
      // FormData is needed because we are uploading a file
      final form = FormData.fromMap({
        'title': title,
        'description': description,
        'type': type,
        if (category != null) 'category': category,
        if (image != null)
          'image': await MultipartFile.fromFile(
            image.path,
            filename: 'issue.jpg',
          ),
      });
      await _dio.post('/issue/createIssue', data: form);
    } on DioException catch (e) {
      final data = e.response?.data;
      throw ComplaintException(
        data is Map ? data['message'].toString() : 'Could not reach the server',
      );
    }
  }

  Future<void> deleteComplaint(String id, {required bool isAdmin}) => _run(
    () => _dio.delete(isAdmin ? '/issue/$id/issue' : '/issue/deleteIssue/$id'),
  );

  Future<void> updateStatus(String id, String status) =>
      _run(() => _dio.patch('/issue/$id/status', data: {'status': status}));

  Future<void> addRemarks(String id, String remarks) => _run(
    () => _dio.patch('/issue/$id/remarks', data: {'adminRemarks': remarks}),
  );

  Future<void> _run(Future<Response> Function() request) async {
    try {
      await request();
    } on DioException catch (e) {
      final data = e.response?.data;
      throw ComplaintException(
        data is Map ? data['message'].toString() : 'Could not reach the server',
      );
    }
  }

  Future<({int upvotes, int downvotes})> vote(
    String id, {
    required bool isUpvote,
  }) async {
    try {
      final res = await _dio.post(
        '/issue/$id/${isUpvote ? 'upvotes' : 'downvotes'}',
      );
      return (
        upvotes: res.data['upvotes'] as int,
        downvotes: res.data['downvotes'] as int,
      );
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

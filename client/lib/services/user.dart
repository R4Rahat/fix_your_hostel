import 'dart:convert';
import 'package:client/core/storage/token_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:client/core/network/api_config.dart';
import 'package:client/core/storage/user_storage.dart';

class UserApi {
  static const String baseUrl = "$apiUrl/users";
  static Future<String?> updateProfile(Map<String, String> data) =>
      _patch('/me', data);

  static Future<String?> changePassword(String current, String next) =>
      _patch('/me/password', {'currentPassword': current, 'newPassword': next});

  static Future<String?> _patch(String path, Map<String, String> data) async {
    try {
      final token = await TokenStorage.get();
      final response = await http.patch(
        Uri.parse('$baseUrl$path'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      );
      final body = jsonDecode(response.body);
      if (response.statusCode != 200) return body['message'];

      // keep the saved user up to date
      if (body['user'] != null) await UserStorage.saveUser(body['user']);
      return null;
    } catch (e) {
      return 'Could not reach the server';
    }
  }

  Future<Map<String, dynamic>> getAllUsers() async {
    final token = await TokenStorage.get();
    var url = Uri.parse('$baseUrl/users');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      debugPrint('response code: ${response.statusCode}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        debugPrint(response.body);
        throw Exception('Server error: ${response.body}');
      }
    } catch (e) {
      debugPrint(e.toString());
      return {};
    }
  }

  Future<Map<String, dynamic>> approveUser(String id) async {
    final token = await TokenStorage.get();
    var url = Uri.parse("$baseUrl/approve/$id");
    try {
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      debugPrint('response code: ${response.statusCode}');
      debugPrint('response body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        debugPrint(response.body);
        throw Exception('Server error: ${response.body}');
      }
    } catch (e) {
      debugPrint(e.toString());
      return {};
    }
  }

  Future<Map<String, dynamic>> deleteUser(String id) async {
    final token = await TokenStorage.get();
    var url = Uri.parse("$baseUrl/user/$id");
    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      debugPrint('response code: ${response.statusCode}');
      debugPrint('response body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        debugPrint(response.body);
        throw Exception('Server error: ${response.body}');
      }
    } catch (e) {
      debugPrint(e.toString());
      return {};
    }
  }
}

import 'dart:convert';
import 'package:client/core/storage/token_storage.dart';
import 'package:http/http.dart' as http;
import 'package:client/core/network/api_config.dart';
class Auth {
  static const String baseUrl = '$apiUrl/auth';
  static Future<Map<String, dynamic>> register(
    Map<String, dynamic> userData,
  ) async {
    final token = await TokenStorage.get();
    var url = Uri.parse('$baseUrl/register');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(userData),
      );
      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Server error: ${response.body}');
      }
    } catch (e) {
      print(e);
      return {};
    }
  }

  static Future<Map<String, dynamic>> login(
    Map<String, dynamic> credentials,
  ) async {
    final token = await TokenStorage.get();
    var url = Uri.parse('$baseUrl/login');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(credentials),
      );
      print('response code: ${response.statusCode}');
      if (response.statusCode == 200 || response.statusCode == 403) {
        return jsonDecode(response.body);
      } else {
        print(response.body);
        throw Exception('Server error: ${response.body}');
      }
    } catch (e) {
      print(e);
      return {};
    }
  }
}

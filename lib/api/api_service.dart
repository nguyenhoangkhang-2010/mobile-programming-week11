import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.0.2.2:5198/api";

  static Future<http.Response> login(String username, String password) {
    return http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"Username": username, "Password": password}),
    );
  }

  static Future<http.Response> register(Map<String, dynamic> data) {
    return http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 5));
  }

  static Future<http.Response> forgotPassword(String email) {
    return http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"Email": email}),
    );
  }

  static Future<http.Response> getResults(int userId) {
    return http.get(Uri.parse('$baseUrl/auth/results/$userId'));
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Map<String, String> _headers({String? token}) {
    final headers = {'Content-Type': 'application/json'};
    if (token != null) headers['Authorization'] = 'Bearer $token';
    return headers;
  }

  // Auth
  static Future<Map<String, dynamic>> register(
      String email, String password) async {
    final res = await http.post(
      Uri.parse(registerUrl),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final res = await http.post(
      Uri.parse(loginUrl),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // Todo CRUD
  static Future<List<dynamic>> getTodos() async {
    final token = await getToken();
    final res = await http.get(
      Uri.parse(todoUrl),
      headers: _headers(token: token),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['data'] as List<dynamic>? ?? [];
  }

  static Future<bool> createTodo(String title, String description) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse(todoUrl),
      headers: _headers(token: token),
      body: jsonEncode({'title': title, 'description': description}),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['status'] == true;
  }

  static Future<bool> updateTodo(
      int id, String title, String description, bool isCompleted) async {
    final token = await getToken();
    final res = await http.put(
      Uri.parse('$todoUrl/$id'),
      headers: _headers(token: token),
      body: jsonEncode(
          {'title': title, 'description': description, 'isCompleted': isCompleted}),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['status'] == true;
  }

  static Future<bool> deleteTodo(int id) async {
    final token = await getToken();
    final res = await http.delete(
      Uri.parse('$todoUrl/$id'),
      headers: _headers(token: token),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['status'] == true;
  }
}

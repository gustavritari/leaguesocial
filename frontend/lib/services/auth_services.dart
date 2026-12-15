import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config.dart';



/*
 *Sköter autentisering och information om den inloggade användaren
 *Tokens och användarens inloggade ID lagras mha
 *FlutterSecureStorage efter en lyckad inloggning
 */
class AuthService {
  static const _storage = FlutterSecureStorage();

  Future<bool> login(String nickname, String password) async {

    final response = await http.post(
      Uri.parse('$apiBaseUrl/users/login'),
      headers: {
        'Content-Type':'application/json'
      },
      body: jsonEncode({
        'nickname': nickname,
        'password': password
      }),
    );

    if(response.statusCode == 200){

      final data = jsonDecode(response.body);

      await _storage.write(
        key:'access_token',
        value:data['access_token'],
      );

      await _storage.write(
        key:'user_id',
        value:data['user']['id'].toString(),
      );

      return true;
    }

    return false;
  }

  Future<bool> register(String nickname, String password) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/users/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nickname': nickname,
        'password': password,
      }),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'access_token');
    }
    Future<String?> getUserId() async {
    return await _storage.read(
      key:'user_id'
    );
  }

  Future<String?> getToken() async {
    return await _storage.read(
      key:'access_token'
    );
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_services.dart';

/// Hanterar vänskapsrelationer och vänförfrågningar.
class FriendService {
  final auth = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await auth.getToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<int?> _myUserId() async {
    final id = await auth.getUserId();
    return int.tryParse(id ?? '');
  }

  Future<Object?> _getJson(Uri uri) async {
    final response = await http.get(uri, headers: await _headers());
    if (response.statusCode != 200) {
      throw FriendServiceException(response.statusCode);
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Map<String, dynamic> _validateUser(Object? value) {
    if (value is! Map<String, dynamic> || value['id'] is! int) {
      throw const FormatException('Förväntade en användare med ett heltals-ID.');
    }
    return value;
  }

  Future<Map<String, dynamic>?> searchUser(String nickname) async {
    final uri = Uri.parse('$apiBaseUrl/users/search').replace(
      queryParameters: {'nickname': nickname},
    );
    try {
      return _validateUser(await _getJson(uri));
    } on FriendServiceException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Skickar en vänförfrågan efter uppslagning av användarnamnet.
  Future<bool> sendFriendRequestByNickname(String nickname) async {
    final user = await searchUser(nickname);
    if (user == null) return false;
    return sendFriendRequestById(user['id']);
  }

  Future<bool> sendFriendRequestById(int targetUserId) async {
    final myId = await _myUserId();
    if (myId == null) return false;

    final response = await http.post(
      Uri.parse('$apiBaseUrl/users/$myId/friends/requests'),
      headers: await _headers(),
      body: jsonEncode({'target_user_id': targetUserId}),
    );
    return response.statusCode == 200;
  }

  Future<List<dynamic>> _getList(String suffix, {String? userKey}) async {
    final myId = await _myUserId();
    if (myId == null) {
      throw StateError('Den inloggade användarens ID saknas eller är ogiltigt.');
    }

    final uri = Uri.parse('$apiBaseUrl/users/$myId/friends$suffix');
    final data = await _getJson(uri);
    if (data is! List) {
      throw const FormatException('Förväntade en lista från vänskapstjänsten.');
    }

    for (final item in data) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Förväntade ett objekt i listan.');
      }
      _validateUser(userKey == null ? item : item[userKey]);
    }
    return data;
  }

  /// Hämtar inkommande vänförfrågningar för den inloggade användaren.
  Future<List<dynamic>> getIncomingRequests() {
    return _getList('/requests', userKey: 'requester');
  }

  Future<List<dynamic>> getOutgoingRequests() {
    return _getList('/requests/outgoing', userKey: 'addressee');
  }

  Future<List<dynamic>> getFriends() {
    return _getList('');
  }

  Future<bool> acceptRequest(int requesterId) async {
    final myId = await _myUserId();
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$apiBaseUrl/users/$myId/friends/requests/$requesterId/accept'),
      headers: headers,
    );

    return response.statusCode == 200;
  }

  Future<bool> declineRequest(int requesterId) async {
    final myId = await _myUserId();
    final headers = await _headers();

    final response = await http.delete(
      Uri.parse('$apiBaseUrl/users/$myId/friends/requests/$requesterId'),
      headers: headers,
    );

    return response.statusCode == 200;
  }

  Future<bool> cancelRequest(int addresseeId) async {
    final myId = await _myUserId();
    final headers = await _headers();

    final response = await http.delete(
      Uri.parse('$apiBaseUrl/users/$myId/friends/requests/$addresseeId/cancel'),
      headers: headers,
    );

    return response.statusCode == 200;
  }

  Future<bool> removeFriend(int friendId) async {
    final myId = await _myUserId();
    final headers = await _headers();

    final response = await http.delete(
      Uri.parse('$apiBaseUrl/users/$myId/friends/$friendId'),
      headers: headers,
    );

    return response.statusCode == 200;
  }

  /// Returnerar 'none' först när alla tre listor har hämtats och validerats.
  /// HTTP-fel och felaktiga svar skickas vidare till den anropande vyn.
  Future<String> getFriendStatus(int targetUserId) async {
    final incoming = await getIncomingRequests();
    final outgoing = await getOutgoingRequests();
    final friends = await getFriends();

    if (friends.any((u) => u['id'] == targetUserId)) {
      return 'friends';
    }
    if (outgoing.any((r) => r['addressee']['id'] == targetUserId)) {
      return 'outgoing';
    }
    if (incoming.any((r) => r['requester']['id'] == targetUserId)) {
      return 'incoming';
    }
    return 'none';
  }
}

class FriendServiceException implements Exception {
  final int statusCode;

  const FriendServiceException(this.statusCode);

  @override
  String toString() => 'Kunde inte hämta uppgifter (HTTP $statusCode).';
}

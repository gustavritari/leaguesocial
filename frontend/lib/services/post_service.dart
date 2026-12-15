import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_services.dart';

/*
 * Sköter kommunikation med servern relaterat till inlägg och profiler
 * 
 * Ansvarar bland annat för att hämta och skapa inlägg, kommentarer,
 * likes och användarprofiler. Sköter även borttagning av
 * inlägg och kommentarer samt hämtning av användarens feed
 */

class PostService {

  //Hämtar inloggad användares feed, innehåller egna samt vänners inlägg.
  Future<List<dynamic>> getFeed() async {

    final auth = AuthService();

    final token = await auth.getToken();
    final userId = await auth.getUserId();

    final response = await http.get(
      Uri.parse(
        '$apiBaseUrl/users/$userId/friends/feed'
      ),
      headers: {
        'Authorization': 'Bearer $token'
      }
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }

  //Växlar användarens like-status för specifikt inlägg
  Future<bool> toggleLike(
    int postId
) async {

  final auth = AuthService();

  final token =
      await auth.getToken();

  final response =
      await http.post(
    Uri.parse(
      '$apiBaseUrl/posts/$postId/like'
    ),

    headers:{
      'Authorization':
      'Bearer $token'
    }
  );

  return response.statusCode == 200;
}


  Future<List<dynamic>>
  getComments(
      int postId
  ) async {

    final feed =
        await getFeed();

    final post =
        feed.firstWhere(
          (p)=>p["id"]==postId
        );

    return post["comments"];
  }


  Future<bool> addComment(
      int postId,
      String body
  ) async {

    final auth = AuthService();

    final token =
        await auth.getToken();

    final response =
        await http.post(
      Uri.parse(
        '$apiBaseUrl/posts/$postId/comments'
      ),

      headers:{
        'Authorization':
        'Bearer $token',
        'Content-Type':
        'application/json'
      },

      body:jsonEncode({
        "body":body
      })
    );

    return response.statusCode==200;
    }
  Future<dynamic> getSinglePost(int postId) async {
    final auth = AuthService();
    final token = await auth.getToken();

    final response = await http.get(
      Uri.parse('$apiBaseUrl/posts/$postId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return null;
  }
  Future<dynamic> createPost(
    String body
  ) async {

    final auth = AuthService();

    final token =
        await auth.getToken();

    final userId =
        await auth.getUserId();

    final response =
        await http.post(

      Uri.parse(
        '$apiBaseUrl/users/$userId/posts'
      ),

      headers: {

        'Authorization':
            'Bearer $token',

        'Content-Type':
            'application/json',
      },

      body: jsonEncode({

        'body': body,

      }),
    );

    if(response.statusCode==200){

      return jsonDecode(
        response.body
      );
    }

    return null;
  }
  Future<List<dynamic>>
  getMyPosts() async {

  final auth =
      AuthService();

  final token =
      await auth.getToken();

  final response =
      await http.get(

    Uri.parse(
      '$apiBaseUrl/users/me/posts'
    ),

    headers:{

      'Authorization':
          'Bearer $token'

    }
  );

  if(response.statusCode==200){

    return jsonDecode(
      response.body
    );
  }

  return [];
  }


  Future<dynamic> getProfile({int? userId}) async {

    final auth = AuthService();

    final token = await auth.getToken();
    final myUserId = await auth.getUserId();

    final targetUserId = userId ?? myUserId;

    final response = await http.get(
      Uri.parse(
        '$apiBaseUrl/users/$targetUserId'
      ),

      headers: {
        'Authorization':
            'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(
        response.body
      );
    }

    return null;
  }
  Future<List<dynamic>> getUserPosts({int? userId}) async {
    final auth = AuthService();

    final token = await auth.getToken();
    final myUserId = await auth.getUserId();

    final targetUserId = userId ?? myUserId;

    final response = await http.get(
      Uri.parse('$apiBaseUrl/users/$targetUserId/posts'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }
  Future<bool> deletePost(int postId) async {
    final auth = AuthService();
    final token = await auth.getToken();

    final response = await http.delete(
      Uri.parse('$apiBaseUrl/posts/$postId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response.statusCode == 200;
  }

  Future<bool> deleteComment(int commentId) async {
    final auth = AuthService();
    final token = await auth.getToken();

    final response = await http.delete(
      Uri.parse('$apiBaseUrl/comments/$commentId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response.statusCode == 200;
  }
}
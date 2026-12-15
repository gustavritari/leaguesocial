import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';

import '../config.dart';
import 'auth_services.dart';

/*
 * Hanterar information om League of Legends (LoL) karaktärer
 * 
 * Läser champion-datan fron den lokala json-filen som hämtades mha RIOT's egen API
 * och tillhandahåller information som namn, titel och ID. Informationen
 * används när användaren väljer sin favorit-champion. Möjlig utveckling finns här för fler användningsområden
 */

class ChampionService {

  Future<List<dynamic>> getChampions() async {
    try {
      final jsonString =
          await rootBundle.loadString(
        'assets/champion.json',
      );

      final json = jsonDecode(jsonString);

      final Map<String, dynamic> data =
          json["data"];

      final champions =
          data.values.toList();

      champions.sort(
        (a, b) => a["name"]
            .toString()
            .compareTo(
              b["name"].toString(),
            ),
      );

      return champions;
    } catch (e) {
      print("Champion loading error: $e");
      return [];
    }
  }

  Future<bool> setFavoriteChampion(
    String championId,
  ) async {
    final auth = AuthService();

    final token = await auth.getToken();
    final userId = await auth.getUserId();

    final response = await http.put(
      Uri.parse(
        '$apiBaseUrl/users/$userId/favorite-champion',
      ),
      headers: {
        'Authorization':
            'Bearer $token',
        'Content-Type':
            'application/json',
      },
      body: jsonEncode({
        "champion": championId,
      }),
    );

    return response.statusCode == 200;
  }
}
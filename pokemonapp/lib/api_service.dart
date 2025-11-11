import 'dart:convert';
import 'package:http/http.dart' as http;
import 'pokemon.dart';

class ApiService {
  static Future<List<Pokemon>> fetchGreenCards() async {
    final url = Uri.parse('https://api.pokemontcg.io/v2/cards?q=types:grass&pageSize=10');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List cards = data['data'];
      return cards.map((json) => Pokemon.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load Pokémon cards');
    }
  }
}

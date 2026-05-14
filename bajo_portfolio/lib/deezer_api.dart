import 'dart:convert';
import 'package:http/http.dart' as http;

class DeezerApi {
  static const String baseUrl = "https://api.deezer.com/search";

  // Search tracks
  static Future<List<dynamic>> searchTracks(String query) async {
    final url = Uri.parse("$baseUrl?q=$query");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data']; // list of tracks
    } else {
      throw Exception("Failed to load tracks");
    }
  }
}

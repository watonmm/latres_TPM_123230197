import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/content_item.dart';

class ApiService {
  static const String _baseUrl = 'https://api.spaceflightnewsapi.net/v4';

  static Future<List<ContentItem>> fetchList(String menu) async {
    final uri = Uri.parse('$_baseUrl/$menu/');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat daftar $menu.');
    }

    final decoded = jsonDecode(response.body);
    final items = _parseResults(decoded);

    return items
        .map((item) => ContentItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static List<dynamic> _parseResults(dynamic decoded) {
    if (decoded is List) {
      return decoded;
    }

    if (decoded is Map<String, dynamic> && decoded['results'] is List) {
      return decoded['results'] as List<dynamic>;
    }

    throw Exception('Format API tidak sesuai.');
  }

  static Future<ContentItem> fetchDetail(String menu, String id) async {
    final uri = Uri.parse('$_baseUrl/$menu/$id/');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat detail $menu.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return ContentItem.fromJson(data);
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';

class NewsService {
  final String apiKey = '0be632134bee42d8bbf876c1fd9a795c';
  final String baseUrl = 'https://newsapi.org/v2';

  // Fungsi fetchArticles menerima parameter query
  Future<List<Article>> fetchArticles(String query) async {
    final String searchKeyword = query.isEmpty 
        ? 'donation OR charity OR aid' // Kata kunci default
        : query;

    // Menggunakan endpoint /everything
    final url = Uri.parse(
        '$baseUrl/everything?q=$searchKeyword&sortBy=publishedAt&language=en&pageSize=10&apiKey=$apiKey');
    
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['status'] == 'ok' && data['articles'] != null) {
          List<dynamic> articlesJson = data['articles'];
          return articlesJson
              .map((json) => Article.fromJson(json))
              .toList();
        } else {
          throw Exception('Gagal memuat berita: ${data['message']}');
        }
      } else {
        throw Exception('Gagal memuat berita. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error saat mengambil data berita: $e');
      throw Exception('Terjadi kesalahan koneksi. Pastikan API Key valid dan koneksi internet stabil.');
    }
  }
}
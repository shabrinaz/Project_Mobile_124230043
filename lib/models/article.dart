import 'package:flutter/material.dart';

class Article {
  final String title;
  final String description;
  final String urlToImage;
  final String url;

  Article({
    required this.title,
    required this.description,
    required this.urlToImage,
    required this.url,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title: json['title'] ?? 'Judul Tidak Tersedia',
      description: json['description'] ?? 'Deskripsi Tidak Tersedia.',
      urlToImage: json['urlToImage'] ?? 'https://via.placeholder.com/300x200?text=No+Image',
      url: json['url'] ?? '',
    );
  }
}
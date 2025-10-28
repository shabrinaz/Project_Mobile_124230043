import 'package:flutter/material.dart';
import 'package:project_akhir_043/main.dart';
import '../models/article.dart';

class ArticleDetailScreen extends StatefulWidget {
  final Article article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool _pointsClaimed = false; 

  void _showPointsNotification() {
    final primaryColor = Theme.of(context).primaryColor;
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          
          title: Row(
            children: [
              Icon(Icons.star, color: primaryColor, size: 30),
              const SizedBox(width: 10),
              const Text('Poin Ditambahkan!', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          
          content: Text(
            'Selamat! Anda mendapatkan +10 Poin virtual karena telah membaca artikel ini sampai akhir.\n\nTotal poin Anda sekarang: $userPoints',
            style: const TextStyle(fontSize: 16),
          ),
          
          actions: <Widget>[
            TextButton(
              child: Text(
                'OKE', 
                style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _claimPoints() {
    if (!_pointsClaimed) {
      setState(() {
        userPoints += 10; 
        _pointsClaimed = true;
      });
      _showPointsNotification();
      print("Total Poin User saat ini: $userPoints"); 
    }
  }

  // Fungsi deteksi scroll mencapai akhir
  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification) {
      final metrics = notification.metrics;
      // Memeriksa jika sudah mencapai batas bawah (extentAfter == 0)
      if (metrics.extentAfter == 0) { 
        _claimPoints();
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Berita'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Gambar Artikel
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  widget.article.urlToImage,
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 250,
                    color: primaryColor.withOpacity(0.3),
                    child: Center(
                      child: Icon(Icons.image_not_supported, color: primaryColor, size: 60),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Judul
              Text(
                widget.article.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),

              // Status Poin
              Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                decoration: BoxDecoration(
                  color: _pointsClaimed ? Colors.green[100] : primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _pointsClaimed ? Colors.green : primaryColor),
                ),
                child: Text(
                  _pointsClaimed ? "Poin +10 Sudah Diklaim" : "Scroll ke bawah untuk mendapatkan +10 Poin",
                  style: TextStyle(
                    color: _pointsClaimed ? Colors.green[800] : primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Deskripsi/Konten (diperbanyak untuk scroll)
              Text(
                // Konten diduplikat 5 kali untuk memastikan bisa discroll
                '${widget.article.description}\n\n' * 5 + 
                '--- ARTIKEL SELESAI ---\n\n' + 
                'Baca lebih lanjut di: ${widget.article.url}',
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}
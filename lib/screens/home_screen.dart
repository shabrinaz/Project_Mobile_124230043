import 'package:flutter/material.dart';
import '../services/news_service.dart';
import '../models/article.dart';
import 'login_screen.dart'; 
import 'article_detail_screen.dart';
import 'profile_screen.dart';
import 'donation_screen.dart'; // Akan diimplementasikan selanjutnya

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0; 
  
  final NewsService _newsService = NewsService();
  String _searchQuery = ''; 
  final TextEditingController _searchController = TextEditingController();
  
  // State untuk Berita 
  late Future<List<Article>> _futureArticles;

  // Menggunakan getter untuk _widgetOptions agar tidak terjadi LateInitializationError
  List<Widget> get _widgetOptions => <Widget>[
    _buildNewsView(),        // Halaman 0: Berita
    const ProfileScreen(),   // Halaman 1: Profile
    const DonationScreen(), // Halaman 2: Donasi
    const Center(child: Text('Halaman Donasi (LBS & Timezone)')),
  ];

  @override
  void initState() {
    super.initState();
    // Panggil pertama kali dengan query kosong (default)
    _futureArticles = _newsService.fetchArticles(_searchQuery);
  }
  
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _performSearch(String query) {
    setState(() {
      _searchQuery = query;
      _futureArticles = _newsService.fetchArticles(_searchQuery);
    });
    FocusScope.of(context).unfocus(); 
  }
  
  // Widget terpisah untuk tampilan Berita
  Widget _buildNewsView() {
    final primaryColor = Theme.of(context).primaryColor;
    
    return Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Cari berita (misal: charity, palestine)...",
                prefixIcon: Icon(Icons.search, color: primaryColor),
                suffixIcon: _searchQuery.isNotEmpty 
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          _performSearch(''); 
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: primaryColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: primaryColor, width: 2),
                ),
              ),
              onSubmitted: _performSearch, 
            ),
          ),
          
          Expanded(
            child: FutureBuilder<List<Article>>(
              future: _futureArticles,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: primaryColor));
                } else if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'Gagal memuat berita: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Tidak ada berita ditemukan untuk kata kunci ini.'));
                } else {
                  return ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      final article = snapshot.data![index];
                      return _buildArticleCard(context, article);
                    },
                  );
                }
              },
            ),
          ),
        ],
      );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0 
            ? (_searchQuery.isEmpty ? 'Berita Donasi Virtual' : 'Hasil Pencarian: "$_searchQuery"')
            : (_selectedIndex == 1 ? 'Profil User' : 'Donasi & Lokasi'),
        ),
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),

      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.article),
            label: 'Berita',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Donasi',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
  
  Widget _buildArticleCard(BuildContext context, Article article) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
      child: Card(
        child: InkWell(
          onTap: () {
            // Navigasi ke Detail Artikel dan memicu rebuild di HomeScreen/ProfileScreen setelah kembali
            Navigator.push(
              context, 
              MaterialPageRoute(
                builder: (context) => ArticleDetailScreen(article: article)
              )
            ).then((_) {
              // Memaksa rebuild HomeScreen
              setState(() {}); 
            });
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  article.urlToImage,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 180,
                    color: primaryColor.withOpacity(0.3),
                    child: Center(
                      child: Icon(Icons.image_not_supported, color: primaryColor, size: 50),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      article.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Baca Selengkapnya >>',
                        style: TextStyle(
                          fontSize: 12,
                          color: primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
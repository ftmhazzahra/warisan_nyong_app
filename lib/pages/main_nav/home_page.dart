import 'package:flutter/material.dart';
import 'package:warisan_nyong_app/core/constants/color.dart';
import 'package:warisan_nyong_app/pages/profile/notification_page.dart';
import 'package:warisan_nyong_app/pages/profile/profile_page.dart';
import 'package:warisan_nyong_app/pages/main_nav/content_detail_page.dart';
import 'package:warisan_nyong_app/pages/main_nav/category_feed_page.dart';

/// --- MODEL DATA REKOMENDASI (Dengan Tanggal) ---
class Recommendation {
  final String name;
  final String category;
  final double rating;
  final String imageUrl;
  final String description; 
  final String mapsLink;    
  final String uploadedDate; // <<< BARU: Properti Tanggal

  Recommendation({
    required this.name,
    required this.category,
    required this.rating,
    required this.imageUrl,
    this.description = "Ini adalah deskripsi konten detail yang lebih panjang. Di sini akan diceritakan sejarah lengkap, keunikan, dan detail penting lainnya mengenai warisan budaya atau tempat wisata ini.",
    this.mapsLink = "https://maps.app.goo.gl/simulasi",
    this.uploadedDate = "15 Okt 2023", // Default Tanggal Mock
  });
}

/// --- DATA DUMMY REKOMENDASI ---
final List<Recommendation> dummyRecommendations = [
  // Menambahkan data tanggal mock ke setiap item
  Recommendation(name: "Tari Lengger", category: "Budaya", rating: 4.8, imageUrl: "dummy", uploadedDate: "Baru saja"),
  Recommendation(name: "Gethuk Goreng", category: "Kuliner", rating: 4.5, imageUrl: "dummy", uploadedDate: "5 hari lalu"),
  Recommendation(name: "Curug Jenggala", category: "Wisata", rating: 4.9, imageUrl: "dummy", uploadedDate: "2 minggu lalu"),
  Recommendation(name: "Ebeg Banyumas", category: "Budaya", rating: 4.7, imageUrl: "dummy", uploadedDate: "1 bln lalu"),
  Recommendation(name: "Pecel Kembang Turi", category: "Kuliner", rating: 4.6, imageUrl: "dummy", uploadedDate: "15 Okt 2023"),
  Recommendation(name: "Batik Banyumasan", category: "Kerajinan", rating: 4.4, imageUrl: "dummy", uploadedDate: "01 Sep 2023"),
  Recommendation(name: "Candi Baturagung", category: "Sejarah", rating: 4.2, imageUrl: "dummy", uploadedDate: "10 Ags 2023"),
];

/// --- DATA DUMMY KATEGORI ---
final List<Map<String, dynamic>> categories = [
  {'label': 'Kuliner', 'icon': Icons.restaurant},
  {'label': 'Budaya', 'icon': Icons.theater_comedy},
  {'label': 'Wisata', 'icon': Icons.landscape},
  {'label': 'Kerajinan', 'icon': Icons.handyman},
  {'label': 'Sejarah', 'icon': Icons.history_edu},
  {'label': 'Event', 'icon': Icons.event},
];

/// --- HALAMAN UTAMA ---
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12.0, top: 6.0, bottom: 6.0),
          child: Image.asset(
            'assets/images/logo.png', // Pastikan path dan nama file benar
            width: 40,
            height: 40,
          ),
        ),
        title: const Text(
          'WarisanNyong',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle, color: Colors.white, size: 30),
            onSelected: (String result) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (result == 'profile') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                } else if (result == 'notification') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotificationPage()),
                  );
                }
              });
            },
            itemBuilder: (BuildContext context) => const [
              PopupMenuItem<String>(
                value: 'profile',
                child: Text('Profil', style: TextStyle(color: kPrimaryColor)),
              ),
              PopupMenuItem<String>(
                value: 'notification',
                child: Text('Notifikasi', style: TextStyle(color: kPrimaryColor)),
              ),
            ],
          ),
        ],
      ),

      /// --- BODY UTAMA (Optimized Scroll) ---
      body: CustomScrollView(
        slivers: [
          /// --- HEADER ---
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Jelajahi Banyumas',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: kPrimaryColor,
                ),
              ),
            ),
          ),

          /// --- KATEGORI (Horizontal Scroll) ---
          SliverToBoxAdapter(
            child: SizedBox(
              height: 130,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 18),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  return _buildCategoryChip(context, cat['label']!, cat['icon'] as IconData, kAccentColor);
                },
              ),
            ),
          ),

          /// --- PEMBATAS ---
          const SliverToBoxAdapter(
            child: Divider(color: kSecondaryBackgroundColor, thickness: 5, height: 30),
          ),

          /// --- REKOMENDASI UNTUKMU ---
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 10.0),
              child: Text(
                'Rekomendasi untukmu',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kPrimaryColor,
                ),
              ),
            ),
          ),

          /// --- LIST REKOMENDASI (Lazy Load) ---
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final reco = dummyRecommendations[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 7.5),
                  child: _buildRecommendationCard(context, reco), // Mengirim context dan reco
                );
              },
              childCount: dummyRecommendations.length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  /// --- WIDGET CHIP KATEGORI ---
  Widget _buildCategoryChip(BuildContext context, String label, IconData icon, Color color) {
    return InkWell(
      onTap: () {
        // NAVIGASI KE HALAMAN DAFTAR KATEGORI
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CategoryFeedPage(categoryName: label),
          ),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(icon, color: kPrimaryColor, size: 36),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 75,
            child: Text(
              label,
              style: const TextStyle(
                color: kPrimaryColor,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }


  /// --- WIDGET CARD REKOMENDASI (MENGANDUNG NAVIGASI) ---
  Widget _buildRecommendationCard(BuildContext context, Recommendation reco) {
    return GestureDetector( // Membungkus dengan GestureDetector
      onTap: () {
        // NAVIGASI KE HALAMAN DETAIL
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ContentDetailPage(content: reco), 
          ),
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: kSecondaryBackgroundColor.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: kPrimaryColor.withValues(alpha: 0.1),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// FOTO / IMAGE TEMP
            Container(
              width: double.infinity,
              height: 180,
              decoration: const BoxDecoration(
                color: kSecondaryBackgroundColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              ),
              child: const Icon(
                Icons.image,
                color: kPrimaryColor,
                size: 60,
              ),
            ),

            /// DETAIL INFORMASI
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        reco.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: kPrimaryColor,
                          fontSize: 18,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // INFORMASI TANGGAL DI SINI
                      Text(
                        reco.uploadedDate, 
                        style: TextStyle(
                          color: kPrimaryColor.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reco.category,
                    style: TextStyle(
                      color: kPrimaryColor.withValues(alpha: 0.7),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, color: kAccentColor, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        reco.rating.toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: kPrimaryColor,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

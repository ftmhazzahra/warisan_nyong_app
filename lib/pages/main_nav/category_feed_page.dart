import 'package:flutter/material.dart';
import 'package:warisan_nyong_app/core/constants/color.dart';
import 'package:warisan_nyong_app/pages/main_nav/content_detail_page.dart';
import 'package:warisan_nyong_app/pages/main_nav/home_page.dart'; // <<< WAJIB DIIMPORT: Ambil model Recommendation dan dummy data

class CategoryFeedPage extends StatelessWidget {
  final String categoryName;

  const CategoryFeedPage({super.key, required this.categoryName});

  // Data disaring berdasarkan categoryName yang diterima
  List<Recommendation> _filterRecommendations() {
    // Memastikan dummyRecommendations dan Recommendation diimpor dari home_page
    return dummyRecommendations.where((reco) => 
      reco.category.toLowerCase() == categoryName.toLowerCase()
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filterRecommendations();

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Kategori: $categoryName',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 1,
      ),
      body: filteredList.isEmpty
          ? Center(
              child: Text(
                'Belum ada konten untuk kategori $categoryName.',
                style: TextStyle(color: kPrimaryColor.withValues(alpha: 0.7)),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final reco = filteredList[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 15.0),
                  child: _buildRecommendationCard(context, reco),
                );
              },
            ),
    );
  }

  /// --- WIDGET CARD REKOMENDASI (Sama seperti di home_page.dart) ---
  Widget _buildRecommendationCard(BuildContext context, Recommendation reco) {
    return GestureDetector( 
      onTap: () {
        // Navigasi ke halaman detail
        Navigator.push(
          context,
          MaterialPageRoute(
            // Memastikan ContentDetailPage menerima model Recommendation dari Home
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
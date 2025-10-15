import 'package:flutter/material.dart';
import 'package:warisan_nyong_app/core/constants/color.dart';
import 'package:warisan_nyong_app/pages/main_nav/home_page.dart'; // Import model Recommendation dari home_page
// import 'package:share_plus/share_plus.dart'; // Package ini diperlukan untuk implementasi nyata

class ContentDetailPage extends StatefulWidget {
  final Recommendation content; 

  const ContentDetailPage({super.key, required this.content});

  @override
  State<ContentDetailPage> createState() => _ContentDetailPageState();
}

class _ContentDetailPageState extends State<ContentDetailPage> {
  double _userRating = 0; 
  bool _hasRated = false;
  // MENGHAPUS: Variabel _mockUploadDate
  // final String _mockUploadDate = "Diunggah pada 15 Oktober 2023";

  @override
  void initState() {
    super.initState();
    _userRating = widget.content.rating; 
  }

  // Helper untuk meluncurkan URL (Simulasi menggunakan SnackBar)
  void _launchUrl(String url) async {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Simulasi membuka link peta: $url'),
            backgroundColor: kPrimaryColor,
        ),
    );
  }

  // FUNGSI BARU: Simulasi Berbagi Konten
  void _shareContent() async {
    final String shareText = 
      "Yuk, cek Warisan Budaya Banyumas: ${widget.content.name}! Baca selengkapnya di WarisanNyong App. (Link: [Simulasi Tautan Konten])";
    
    // Dalam implementasi nyata:
    // await Share.share(shareText); 

    // Simulasi di frontend:
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Simulasi Share: Berbagi konten ${widget.content.name}'),
        backgroundColor: Colors.blueGrey,
      ),
    );
  }


  // Widget untuk menampilkan bintang
  Widget _buildRatingStars(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Beri Penilaian Anda:",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: kPrimaryColor,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final int starIndex = index + 1;
            return IconButton(
              icon: Icon(
                starIndex <= _userRating ? Icons.star : Icons.star_border,
                color: starIndex <= _userRating ? kAccentColor : Colors.grey,
                size: 35,
              ),
              onPressed: () {
                setState(() {
                  _userRating = starIndex.toDouble();
                  _hasRated = true;
                });
                // TODO: Di sini adalah tempat Anda mengirim _userRating ke Backend
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Anda memberi rating $_userRating bintang! (Simulasi Update Backend)'),
                    backgroundColor: kAccentColor,
                  ),
                );
              },
            );
          }),
        ),
        if (_hasRated)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Center(
              child: Text(
                'Terima kasih atas penilaian Anda!',
                style: TextStyle(color: kPrimaryColor.withValues(alpha: 0.8), fontStyle: FontStyle.italic),
              ),
            ),
          ),
        const Divider(height: 40, color: kSecondaryBackgroundColor),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: CustomScrollView(
        slivers: <Widget>[
          // --- AppBar dengan Gambar yang Ditarik ---
          SliverAppBar(
            expandedHeight: 250.0,
            floating: true,
            pinned: true,
            snap: false,
            backgroundColor: kPrimaryColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              widget.content.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Text(
                widget.content.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              background: Container(
                color: kSecondaryBackgroundColor, // Placeholder untuk Gambar Utama
                child: const Icon(Icons.image, color: kPrimaryColor, size: 80),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: _shareContent, // <<< Memanggil fungsi Share
              ),
            ],
          ),

          // --- BODY UTAMA KONTEN DETAIL ---
          SliverList(
            delegate: SliverChildListDelegate(
              [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // --- Judul & Kategori ---
                      Text(
                        widget.content.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: kPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // --- INFORMASI TANGGAL UPLOAD ---
                      Text(
                        // Menggunakan properti dari model (Asumsi sudah ditambahkan di home_page.dart)
                        'Terakhir diperbarui: ${widget.content.uploadedDate}', 
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: kPrimaryColor.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 15),

                      Row(
                        children: [
                          const Icon(Icons.label, color: kAccentColor, size: 20),
                          const SizedBox(width: 5),
                          Text(
                            widget.content.category,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: kPrimaryColor.withValues(alpha: 0.8),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.star, color: kAccentColor, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            widget.content.rating.toString(), 
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: kPrimaryColor,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 30, color: kSecondaryBackgroundColor),

                      // --- Deskripsi Konten ---
                      const Text(
                        "Tentang Warisan:",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: kPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.content.description,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: kPrimaryColor.withValues(alpha: 0.9),
                        ),
                      ),
                      const Divider(height: 40, color: kSecondaryBackgroundColor),

                      // --- FITUR RATING BARU ---
                      _buildRatingStars(context),
                      // --- Akhir FITUR RATING BARU ---

                      // --- Lokasi & Maps ---
                      const Text(
                        "Lokasi:",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: kPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: kSecondaryBackgroundColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.pin_drop, color: kPrimaryColor),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                widget.content.mapsLink,
                                style: const TextStyle(color: kPrimaryColor, fontSize: 16),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // Tombol navigasi Maps (sekarang memanggil _launchUrl)
                            IconButton(
                              icon: const Icon(Icons.open_in_new, color: kAccentColor),
                              onPressed: () => _launchUrl(widget.content.mapsLink),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 50),
                      
                      // --- Tombol Aksi ---
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _launchUrl(widget.content.mapsLink),
                          icon: const Icon(Icons.directions, color: Colors.white),
                          label: const Text('Lihat di Peta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kAccentColor,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

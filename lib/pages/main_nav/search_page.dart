import 'package:flutter/material.dart';
import 'package:warisan_nyong_app/core/constants/color.dart';
import 'package:warisan_nyong_app/pages/main_nav/content_detail_page.dart';
// PENTING: Import semua yang dibutuhkan dari home_page
import 'package:warisan_nyong_app/pages/main_nav/home_page.dart' show Recommendation, dummyRecommendations, categories;

// Akses data global yang diimpor secara langsung
final List<Recommendation> _recommendations = dummyRecommendations;
final List<Map<String, dynamic>> _categoriesData = categories; 

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String _currentQuery = '';

  // Data Dummy untuk Pencarian Populer dan Riwayat
  final List<String> _popularSearches = [
    "Curug Jenggala",
    "Tari Lengger",
    "Baturaden",
    "Gethuk Goreng",
    "Museum Banyumas"
  ];

  // Simulasi Riwayat Pencarian (Harusnya disimpan di shared_preferences/db)
  List<String> _history = ["Gethuk Goreng", "Tari Lengger"];

  @override
  void initState() {
    super.initState();
    // Mendengarkan perubahan pada search bar
    _searchController.addListener(() {
      setState(() {
        _currentQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearHistory() {
    setState(() {
      _history = [];
    });
  }

  // Helper function untuk mendapatkan hasil yang difilter
  List<Recommendation> _getFilteredResults() {
     if (_currentQuery.isEmpty) {
        // Jika query kosong, tampilkan semua rekomendasi
        return _recommendations;
    }
    // Jika ada query, filter berdasarkan nama atau kategori
    return _recommendations.where((reco) {
      return reco.name.toLowerCase().contains(_currentQuery.toLowerCase()) ||
             reco.category.toLowerCase().contains(_currentQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text('Pencarian', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: kPrimaryColor,
        automaticallyImplyLeading: false, // Menghilangkan tombol back
      ),
      body: CustomScrollView(
        slivers: [
          /// --- SEARCH BAR ---
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildSearchBar(),
            ),
          ),

          /// --- KONTEN BERDASARKAN QUERY ---
          _currentQuery.isEmpty
              ? _buildExplorationContent(context) 
              : _buildSearchResults(context), // Mode Pencarian Aktif
        ],
      ),
    );
  }

  /// --- WIDGET SEARCH BAR ---
  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Cari warisan, budaya, kuliner...',
        prefixIcon: const Icon(Icons.search, color: kPrimaryColor),
        suffixIcon: _currentQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, color: kPrimaryColor),
                onPressed: () {
                  _searchController.clear();
                  FocusScope.of(context).unfocus(); // Hilangkan fokus keyboard
                },
              )
            : null,
        filled: true,
        fillColor: kSecondaryBackgroundColor.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
      ),
    );
  }

  /// --- 1. KONTEN EKSPLORASI (Jika Query Kosong) ---
  Widget _buildExplorationContent(BuildContext context) {
    // Tampilkan SEMUA kategori yang ada di categoriesData (7 item)
    final allCategories = _categoriesData;

    return SliverList(
      delegate: SliverChildListDelegate(
        [
          // --- Pencarian Populer ---
          const Padding(
            padding: EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 8.0),
            child: Text(
              'Pencarian Populer',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: kPrimaryColor,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Wrap(
              spacing: 8.0, 
              runSpacing: 8.0, 
              children: _popularSearches.map((term) {
                return ActionChip(
                  label: Text(term),
                  backgroundColor: kSecondaryBackgroundColor.withValues(alpha: 0.5),
                  labelStyle: const TextStyle(color: kPrimaryColor),
                  onPressed: () {
                    _searchController.text = term;
                    _searchController.selection = TextSelection.fromPosition(TextPosition(offset: term.length));
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          // --- Riwayat Pencarian ---
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Pencarian',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: kPrimaryColor,
                  ),
                ),
                if (_history.isNotEmpty)
                  GestureDetector(
                    onTap: _clearHistory,
                    child: const Text(
                      'Hapus Semua',
                      style: TextStyle(
                        color: kAccentColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ..._history.map((term) => ListTile(
                title: Text(term, style: const TextStyle(color: kPrimaryColor)),
                leading: Icon(Icons.history, color: kPrimaryColor.withValues(alpha: 0.7)),
                trailing: Icon(Icons.arrow_forward_ios, size: 16, color: kPrimaryColor.withValues(alpha: 0.5)),
                onTap: () {
                  _searchController.text = term;
                  _searchController.selection = TextSelection.fromPosition(TextPosition(offset: term.length));
                },
              )).toList(),
          if (_history.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Belum ada riwayat pencarian.',
                style: TextStyle(color: kPrimaryColor.withValues(alpha: 0.7)),
              ),
            ),
          const Divider(height: 20),


          // --- Jelajahi Kategori (SEMUA 7 ITEM) ---
          const Padding(
            padding: EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 8.0),
            child: Text(
              'Jelajahi Kategori',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: kPrimaryColor,
              ),
            ),
          ),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              itemCount: allCategories.length, // SEMUA ITEM (7)
              separatorBuilder: (_, __) => const SizedBox(width: 18),
              itemBuilder: (context, index) {
                final cat = allCategories[index];
                return _buildCategoryChip(context, cat['label'] as String, cat['icon'] as IconData);
              },
            ),
          ),
          
          const SizedBox(height: 80),
        ],
      ),
    );
  }


  /// --- 2. HASIL PENCARIAN (Mode Pencarian Aktif) ---
  Widget _buildSearchResults(BuildContext context) {
    final filteredResults = _getFilteredResults();
    final resultCount = filteredResults.length;

    return SliverList(
      delegate: SliverChildListDelegate(
        [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 10.0),
            child: Text(
              'Hasil Pencarian untuk "$_currentQuery" ($resultCount ditemukan)',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: kPrimaryColor,
              ),
            ),
          ),
          if (filteredResults.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 50.0),
                child: Text(
                  'Tidak ditemukan hasil untuk "$_currentQuery"',
                  style: TextStyle(color: kPrimaryColor.withValues(alpha: 0.7)),
                ),
              ),
            ),
          ...filteredResults.map((reco) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 7.5),
                child: _buildRecommendationCard(context, reco),
              )),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  /// --- WIDGET CHIP KATEGORI (untuk eksplorasi) ---
  Widget _buildCategoryChip(BuildContext context, String label, IconData icon) {
    return InkWell(
      onTap: () {
        _searchController.text = label;
        _searchController.selection = TextSelection.fromPosition(TextPosition(offset: label.length));
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kAccentColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: kAccentColor, width: 2),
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

  /// --- WIDGET CARD REKOMENDASI (MENGANDUNG NAVIGASI & TANGGAL) ---
  Widget _buildRecommendationCard(BuildContext context, Recommendation reco) {
    return GestureDetector(
      onTap: () {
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
                        reco.uploadedDate, // <<< Mengakses properti tanggal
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

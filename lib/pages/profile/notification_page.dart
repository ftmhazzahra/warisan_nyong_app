import 'package:flutter/material.dart';
import 'package:warisan_nyong_app/core/constants/color.dart';
import 'package:warisan_nyong_app/pages/main_nav/content_detail_page.dart';
import 'package:warisan_nyong_app/pages/main_nav/home_page.dart' show Recommendation, dummyRecommendations; // Import data konten

// --- Model Data Sederhana untuk Notifikasi ---
class NotificationItem {
  final String title;
  final String description;
  final String time;
  final String type; 
  final String? contentId; // Kunci baru: ID konten yang dituju

  NotificationItem({
    required this.title,
    required this.description,
    required this.time,
    required this.type,
    this.contentId, // Jadikan opsional, karena tidak semua notif butuh konten
  });
}

// Data Dummy Notifikasi yang Disesuaikan
final List<NotificationItem> dummyNotifications = [
  NotificationItem(
    title: "Aktivitas: Login Baru",
    description: "Akun Anda baru saja digunakan untuk login dari perangkat baru.",
    time: "Baru saja",
    type: "system",
  ),
  NotificationItem(
    title: "Warisan Populer!",
    description: "Unggahan Anda 'Tari Lengger' telah dilihat oleh 500 pengguna dan menjadi Populer.",
    time: "1 jam yang lalu",
    type: "activity",
    contentId: "Tari Lengger", // ID konten
  ),
  NotificationItem(
    title: "Konten Baru di Kuliner",
    description: "Ada 3 warisan kuliner baru yang mungkin Anda suka. Cek sekarang!",
    time: "3 jam yang lalu",
    type: "promotion",
    contentId: "Gethuk Goreng", // ID konten
  ),
  NotificationItem(
    title: "Peringatan",
    description: "Mohon lengkapi profil Anda untuk pengalaman penuh.",
    time: "1 hari yang lalu",
    type: "system",
  ),
  NotificationItem(
    title: "Trending: Curug Jenggala",
    description: "Curug Jenggala sedang ramai dibicarakan minggu ini.",
    time: "2 hari yang lalu",
    type: "promotion",
    contentId: "Curug Jenggala", // ID konten
  ),
];

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  // Helper untuk menentukan ikon berdasarkan tipe notifikasi
  IconData _getIconForType(String type) {
    switch (type) {
      case 'activity':
        return Icons.trending_up;
      case 'system':
        return Icons.security;
      case 'promotion':
        return Icons.local_activity;
      default:
        return Icons.notifications_active;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Notifikasi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(10.0),
        itemCount: dummyNotifications.length,
        itemBuilder: (context, index) {
          final item = dummyNotifications[index];
          return Container(
            decoration: BoxDecoration(
              color: kSecondaryBackgroundColor.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              leading: Icon(
                _getIconForType(item.type),
                color: kAccentColor,
                size: 28,
              ),
              title: Text(
                item.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: kPrimaryColor,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  item.description,
                  style: TextStyle(color: kPrimaryColor.withValues(alpha: 0.8)),
                ),
              ),
              trailing: Text(
                item.time,
                style: TextStyle(color: kPrimaryColor.withValues(alpha: 0.6), fontSize: 12),
              ),
              onTap: () {
                // Navigasi ke halaman detail notifikasi
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NotificationDetailPage(notification: item),
                  ),
                );
              },
            ),
          );
        },
        separatorBuilder: (context, index) => const SizedBox(height: 8),
      ),
    );
  }
}

/// Halaman detail notifikasi (dummy/simple)
class NotificationDetailPage extends StatelessWidget {
  final NotificationItem notification;

  const NotificationDetailPage({super.key, required this.notification});

  // Helper untuk mencari konten berdasarkan ID (simulasi API call)
  Recommendation? _findContentById(String? id) {
    if (id == null) return null;
    return dummyRecommendations.firstWhere(
      (reco) => reco.name == id, // Simulasikan ID konten adalah namanya
      orElse: () => throw Exception('Konten tidak ditemukan'),
    );
  }


  @override
  Widget build(BuildContext context) {
    final bool hasContentLink = notification.contentId != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Notifikasi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: kBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kPrimaryColor)),
            const SizedBox(height: 8),
            Text(
              notification.time,
              style: TextStyle(color: kPrimaryColor.withValues(alpha: 0.6), fontSize: 12),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kSecondaryBackgroundColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                notification.description,
                style: TextStyle(color: kPrimaryColor.withValues(alpha: 0.85), fontSize: 16),
              ),
            ),
            const SizedBox(height: 20),
            
            // --- Tombol Lihat Konten Terkait ---
            if (hasContentLink)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: kAccentColor),
                  onPressed: () {
                    final content = _findContentById(notification.contentId);
                    if (content != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ContentDetailPage(content: content),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Konten tidak ditemukan. (Error ID)'), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: const Text('Lihat Konten Terkait'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

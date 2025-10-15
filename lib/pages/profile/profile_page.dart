import 'package:flutter/material.dart';
import 'package:warisan_nyong_app/core/constants/color.dart';
import 'package:warisan_nyong_app/pages/auth/auth_page.dart'; // Import AuthPage untuk navigasi Logout

// Data Profil Dummy yang Diambil Setelah Login
class UserProfile {
  final String username;
  final String email;
  final String joinDate;

  UserProfile({
    required this.username,
    required this.email,
    required this.joinDate,
  });

  // Contoh metode untuk simulasi update
  UserProfile copyWith({String? username, String? email}) {
    return UserProfile(
      username: username ?? this.username,
      email: email ?? this.email,
      joinDate: this.joinDate,
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfile? _profileData;
  bool _isLoading = true;
  bool _isEditing = false;
  final TextEditingController _usernameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  // Simulasi pengambilan data profil dari backend (operasi READ)
  void _loadUserProfile() async {
    await Future.delayed(const Duration(milliseconds: 700));

    // Data yang seharusnya diambil dari sesi atau API
    final fetchedData = UserProfile(
      username: "BanyumasNgapak",
      email: "banyumas.ngapak@mail.com",
      joinDate: 'Bergabung sejak 2023',
    );

    if (mounted) {
      setState(() {
        _profileData = fetchedData;
        _isLoading = false;
        _usernameController.text = fetchedData.username; // Sinkronkan controller
      });
    }
  }

  // Simulasi penyimpanan perubahan ke backend (operasi UPDATE)
  void _saveProfileChanges() async {
    if (_profileData == null || _usernameController.text == _profileData!.username) {
      setState(() => _isEditing = false);
      return; // Tidak ada perubahan
    }

    setState(() => _isLoading = true);

    // Simulasi API call UPDATE
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      final updatedData = _profileData!.copyWith(username: _usernameController.text);

      setState(() {
        _profileData = updatedData;
        _isLoading = false;
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui!'), backgroundColor: Colors.green),
      );
    }
  }

  // Logika Logout (gabungan Backend & Frontend)
  void _performLogout() async {
    setState(() => _isLoading = true);
    
    // 1. Simulasi panggilan ke Backend (menghancurkan sesi/token)
    await Future.delayed(const Duration(milliseconds: 500));

    // 2. Frontend: Membersihkan data lokal (SharedPreferences, dll. - Disimulasikan)

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda berhasil Log Out.'), backgroundColor: kPrimaryColor),
      );
      
      // 3. Navigasi ke AuthPage dan menghapus semua riwayat navigasi
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AuthPage()),
        (route) => false,
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kSecondaryBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kPrimaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Profil',
          style: TextStyle(
            color: kPrimaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          // Tombol Edit/Save
          if (!_isLoading)
            IconButton(
              icon: Icon(
                _isEditing ? Icons.done : Icons.edit,
                color: kPrimaryColor,
              ),
              onPressed: () {
                if (_isEditing) {
                  _saveProfileChanges(); // Simpan perubahan
                } else {
                  setState(() => _isEditing = true); // Masuk mode edit
                }
              },
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: kPrimaryColor))
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Avatar Profil
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: kAccentColor.withValues(alpha: 0.25),
                      child: const Icon(
                        Icons.person,
                        size: 60,
                        color: kPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Username (Tampilkan Text atau TextField)
                    _isEditing
                        ? TextField(
                            controller: _usernameController,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: kPrimaryColor,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Masukkan Username Baru',
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          )
                        : Text(
                            _profileData!.username,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: kPrimaryColor,
                            ),
                          ),

                    const SizedBox(height: 4),

                    // Email (Tampilkan data dari state)
                    Text(
                      _profileData!.email,
                      style: TextStyle(
                        fontSize: 14,
                        color: kPrimaryColor.withValues(alpha: 0.7),
                      ),
                    ),
                    
                    const SizedBox(height: 8),

                    // Tanggal Bergabung
                    Text(
                      _profileData!.joinDate,
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: kPrimaryColor.withValues(alpha: 0.5),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Tombol Logout
                    ElevatedButton.icon(
                      onPressed: _performLogout, // Memanggil fungsi logout
                      icon: const Icon(Icons.logout, color: Colors.white),
                      label: const Text(
                        'LogOut',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
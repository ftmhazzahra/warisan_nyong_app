import 'package:flutter/material.dart';
import 'package:warisan_nyong_app/core/constants/color.dart';
import 'package:warisan_nyong_app/pages/main_nav/main_navigation_shell.dart';
import 'package:warisan_nyong_app/pages/main_nav/home_page.dart' show categories;

// Simulasi Image Source (dari package:image_picker)
enum ImageSource { camera, gallery }

class UploadPage extends StatefulWidget {
  final ValueNotifier<bool> isDirtyNotifier;
  
  UploadPage({super.key, required this.isDirtyNotifier});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCategory; 
  bool _isImagePicked = false;
  bool _isUploading = false;
  
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _placeNameController = TextEditingController();
  final TextEditingController _mapsLinkController = TextEditingController();
  final TextEditingController _hashtagController = TextEditingController();

  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = categories.isNotEmpty ? categories.first['label'] as String? : null;
    
    _titleController.addListener(_updateDirtyState);
    _descriptionController.addListener(_updateDirtyState);
    _placeNameController.addListener(_updateDirtyState);
    _mapsLinkController.addListener(_updateDirtyState);
    _hashtagController.addListener(_updateDirtyState);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _placeNameController.dispose();
    _mapsLinkController.dispose();
    _hashtagController.dispose();
    super.dispose();
  }
  
  void _updateDirtyState() {
    final bool currentDirtyStatus = _titleController.text.isNotEmpty ||
        _descriptionController.text.isNotEmpty ||
        _placeNameController.text.isNotEmpty ||
        _mapsLinkController.text.isNotEmpty ||
        _hashtagController.text.isNotEmpty ||
        _isImagePicked;

    if (_isDirty != currentDirtyStatus) {
      setState(() {
        _isDirty = currentDirtyStatus;
      });
      widget.isDirtyNotifier.value = _isDirty;
    }
  }

  void _uploadContent() async {
    if (!_formKey.currentState!.validate() || !_isImagePicked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isImagePicked ? 'Mohon lengkapi semua data yang wajib diisi.' : 'Anda wajib menambahkan foto atau gambar.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _isDirty = false;
      widget.isDirtyNotifier.value = false;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isUploading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Konten ${_titleController.text} berhasil dipublikasikan! Mengarahkan ke Beranda.',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      
      _formKey.currentState!.reset();
      _titleController.clear();
      _descriptionController.clear();
      _placeNameController.clear();
      _mapsLinkController.clear();
      _hashtagController.clear();
      setState(() {
        _isImagePicked = false;
        _selectedCategory = categories.isNotEmpty ? categories.first['label'] as String? : null;
      });
      
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const MainNavigationShell()),
      );
    }
  }

  void _previewContent() {
    if (!_formKey.currentState!.validate() || !_isImagePicked) {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isImagePicked ? 'Mohon lengkapi semua data yang wajib diisi.' : 'Anda wajib menambahkan foto atau gambar untuk pratinjau.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: kSecondaryBackgroundColor,
      builder: (BuildContext context) {
        final String title = _titleController.text;
        final String category = _selectedCategory ?? 'Belum Dipilih'; 
        final String placeName = _placeNameController.text;
        final String mapsLink = _mapsLinkController.text;
        final String hashtag = _hashtagController.text.isEmpty ? 'Tidak ada' : _hashtagController.text;
        final String description = _descriptionController.text;

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20, 
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pratinjau Konten', 
                    style: TextStyle(
                      color: kPrimaryColor, 
                      fontWeight: FontWeight.bold, 
                      fontSize: 20
                    )
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: kPrimaryColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(color: kPrimaryColor),
              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                height: 150,
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: kAccentColor.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.image, color: kPrimaryColor, size: 60),
              ),

              _buildPreviewItem('Judul:', title),
              _buildPreviewItem('Kategori:', category),
              _buildPreviewItem('Lokasi (Nama Tempat):', placeName),
              if (mapsLink.isNotEmpty)
                _buildPreviewItem('Tautan Maps:', mapsLink, isLink: true),
              _buildPreviewItem('Hastag:', hashtag),
              const SizedBox(height: 10),
              
              const Text('Deskripsi & Cerita Singkat:', style: TextStyle(fontWeight: FontWeight.bold, color: kPrimaryColor)),
              _buildPreviewItem('', description, isMultiline: true),
              
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccentColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Lanjutkan Unggah', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    Navigator.of(context).pop();
                    _uploadContent();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreviewItem(String label, String value, {bool isLink = false, bool isMultiline = false}) {
    if (!isMultiline) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 140,
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: kPrimaryColor)),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  color: isLink ? Colors.blue.shade800 : kPrimaryColor.withValues(alpha: 0.9),
                  decoration: isLink ? TextDecoration.underline : TextDecoration.none,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 5.0, bottom: 15.0),
      child: Text(
        value,
        style: TextStyle(
          color: kPrimaryColor.withValues(alpha: 0.9),
          height: 1.5,
        ),
      ),
    );
  }

  // --- FUNGSI BARU: Simulasi Pemilihan Sumber Media ---
  Future<void> _showMediaSourceSelection() async {
    final result = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: kSecondaryBackgroundColor,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_library, color: kPrimaryColor),
              title: const Text('Pilih dari Galeri', style: TextStyle(color: kPrimaryColor)),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: kPrimaryColor),
              title: const Text('Ambil Foto Baru', style: TextStyle(color: kPrimaryColor)),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            // Tambahkan padding bawah untuk keamanan
            const SizedBox(height: 20), 
          ],
        );
      },
    );

    // Proses hasil pemilihan (simulasi)
    if (result != null) {
        // --- SIMULASI BAHWA GAMBAR BERHASIL DIPILIH ---
        // (Dalam implementasi nyata, di sini akan ada kode image_picker)
        setState(() {
            _isImagePicked = true;
            _updateDirtyState();
        });
        
        String sourceText = result == ImageSource.camera ? "Kamera" : "Galeri";
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Simulasi: Gambar berhasil diambil dari $sourceText!'),
                backgroundColor: Colors.green,
            ),
        );
    } else if (_isImagePicked) {
        // Jika pengguna menutup modal dan sudah ada gambar sebelumnya (optional: bisa dibiarkan)
    } else {
        // Pengguna menutup modal tanpa memilih
        setState(() {
            _isImagePicked = false;
            _updateDirtyState();
        });
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Pemilihan media dibatalkan.'),
                backgroundColor: kPrimaryColor,
            ),
        );
    }
  }


  // --- FUNGSI LAMA DIGANTI DENGAN YANG BARU ---
  void _pickImage() {
    _showMediaSourceSelection();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Unggah Konten',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImagePicker(context),
              const SizedBox(height: 25),
              _buildSectionTitle('Judul Konten'),
              _buildTextFormField(
                controller: _titleController,
                hintText: 'Contoh: Tari Lengger Kalibening',
                icon: Icons.title,
                validator: (value) => value!.isEmpty ? 'Judul konten wajib diisi.' : null,
              ),
              const SizedBox(height: 25),
              _buildSectionTitle('Deskripsi & Cerita Singkat'),
              _buildDescriptionField(),
              const SizedBox(height: 25),
              _buildSectionTitle('Kategori Utama'),
              _buildCategoryDropdown(),
              const SizedBox(height: 25),
              _buildSectionTitle('Nama Tempat atau Desa'),
              _buildTextFormField(
                controller: _placeNameController,
                hintText: 'Contoh: Desa Wisata Dawuhan',
                icon: Icons.location_on_outlined,
                validator: (value) => value!.isEmpty ? 'Nama tempat wajib diisi.' : null,
              ),
              const SizedBox(height: 25),
              _buildSectionTitle('Tautan Google Maps'),
              _buildTextFormField(
                controller: _mapsLinkController,
                hintText: 'Masukkan link Google Maps (Opsional)',
                icon: Icons.link,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (!value.startsWith('http') || !value.contains('google.com/maps')) {
                      return 'Format tautan harus URL Google Maps yang valid.';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 25),
              _buildSectionTitle('Hastag'),
              _buildTextFormField(
                controller: _hashtagController,
                hintText: 'e.g. #Batik #Kuliner',
                icon: Icons.tag,
              ),
              const SizedBox(height: 40),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _previewContent,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kSecondaryBackgroundColor,
                        foregroundColor: kPrimaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: const BorderSide(color: kPrimaryColor, width: 1.5)
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Pratinjau',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _uploadContent,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kAccentColor,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: _isUploading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              'Unggah Sekarang',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: kPrimaryColor,
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String hintText,
    String? Function(String?)? validator,
    IconData? icon,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      style: const TextStyle(color: kPrimaryColor),
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon, color: kPrimaryColor) : null,
        hintText: hintText,
        hintStyle: TextStyle(color: kPrimaryColor.withValues(alpha: 0.6)),
        fillColor: kSecondaryBackgroundColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide.none,
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: kAccentColor, width: 2),
        ),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      minLines: 5,
      maxLines: 10,
      validator: (value) => value!.isEmpty ? 'Deskripsi wajib diisi.' : null,
      style: const TextStyle(color: kPrimaryColor),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.description_outlined, color: kPrimaryColor),
        hintText: 'Ceritakan detail, sejarah, dan keunikan warisan ini',
        hintStyle: TextStyle(color: kPrimaryColor.withValues(alpha: 0.6)),
        fillColor: kSecondaryBackgroundColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide.none,
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: kAccentColor, width: 2),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedCategory,
      style: const TextStyle(color: kPrimaryColor, fontSize: 16),
      dropdownColor: kSecondaryBackgroundColor,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.category_outlined, color: kPrimaryColor),
        hintText: 'Pilih Kategori',
        hintStyle: TextStyle(color: kPrimaryColor.withValues(alpha: 0.6)),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: kAccentColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        filled: true,
        fillColor: kSecondaryBackgroundColor,
      ),
      isDense: true,
      isExpanded: true,
      items: categories
          .map((Map<String, dynamic> item) => DropdownMenuItem<String>(
                value: item['label'] as String,
                child: Text(item['label'] as String, style: const TextStyle(color: kPrimaryColor)),
              ))
          .toList(),
      onChanged: (String? newValue) {
        setState(() {
          _selectedCategory = newValue;
          _updateDirtyState();
        });
      },
      validator: (value) => value == null ? 'Pilih kategori.' : null,
    );
  }

  Widget _buildImagePicker(BuildContext context) {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: kSecondaryBackgroundColor.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: _isImagePicked ? Colors.green : kAccentColor,
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isImagePicked ? Icons.check_circle : Icons.camera_alt,
              color: _isImagePicked ? Colors.green : kAccentColor,
              size: 50,
            ),
            const SizedBox(height: 10),
            Text(
              _isImagePicked ? 'Foto berhasil ditambahkan!' : 'Ketuk untuk Unggah Media',
              style: TextStyle(
                color: _isImagePicked ? Colors.green : kPrimaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Format : JPG atau PNG. Maksimal 10 file',
              style: TextStyle(
                color: kPrimaryColor.withValues(alpha: 0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
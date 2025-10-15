import 'package:flutter/material.dart';
import 'package:warisan_nyong_app/core/constants/color.dart';
import 'home_page.dart';
import 'search_page.dart';
import 'upload_page.dart';
import 'package:warisan_nyong_app/pages/profile/profile_page.dart'; 

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
} 

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;
  final ValueNotifier<bool> _isUploadFormDirty = ValueNotifier(false);

  @override
  void dispose() {
    _isUploadFormDirty.dispose();
    super.dispose();
  }

  late final List<Widget> _widgetOptions = <Widget>[
    const HomePage(), 
    // PERBAIKAN: Memberikan isDirtyNotifier ke UploadPage
    UploadPage(isDirtyNotifier: _isUploadFormDirty), 
    const SearchPage(), 
  ];

  Future<void> _onItemTapped(int index) async {
    if (_selectedIndex == 1 && _isUploadFormDirty.value) {
      final bool? confirm = await _showExitConfirmationDialog(context);
      if (confirm == true) {
        _isUploadFormDirty.value = false;
        setState(() {
          _selectedIndex = index;
        });
      }
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  Future<bool?> _showExitConfirmationDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: kBackgroundColor,
          title: const Text('Perhatian!', style: TextStyle(color: kPrimaryColor)),
          content: const Text(
            'Anda memiliki perubahan yang belum disimpan di halaman Unggah. Yakin ingin meninggalkan halaman ini?',
            style: TextStyle(color: kPrimaryColor),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('BATAL', style: TextStyle(color: kPrimaryColor)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: kAccentColor),
              child: const Text('YA, TINGGALKAN'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.upload),
            label: 'Upload',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Pencarian',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
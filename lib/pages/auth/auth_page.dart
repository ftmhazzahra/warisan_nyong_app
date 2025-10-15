import 'package:flutter/material.dart';
import 'package:warisan_nyong_app/core/constants/color.dart';
import 'signup_page.dart';
import 'login_page.dart';

class AuthPage extends StatelessWidget{
  const AuthPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // --- Logo Aplikasi ---
              Image.asset(
                'assets/images/logo.png', // <-- Pastikan path dan nama file ini benar
                width: 300,
                height: 300,
              ),
              const SizedBox(height: 0),
              // --- Nama Aplikasi ---
              const Text(
                'Warisan Nyong',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryColor,
                ),
              ),
              const SizedBox(height: 10),
              // --- Tagline Aplikasi ---
              const Text(
                'Menjaga Warisan, Merajut Cerita',
                style: TextStyle(
                  fontSize: 16,
                  color: kPrimaryColor,
                ),
              ),
              const SizedBox(height: 40),
              // --- Tombol Masuk ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                    );
                  },
                  child: const Text('MASUK', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
              // --- Tombol Daftar ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SignupPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccentColor, // Warna Oranye
                  ),
                  child: const Text('DAFTAR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
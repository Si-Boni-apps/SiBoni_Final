import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../backend/providers/auth_provider.dart';
import '../../../backend/providers/progress_provider.dart';

class Profil extends StatefulWidget {
  const Profil({super.key});

  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  int _totalScore = 0;
  String _userId = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadTotal();
  }

  Future<void> _loadTotal() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;
    _userId = user.id;
    final summary = await context.read<ProgressProvider>().getUserSummary(user.id);
    if (mounted) {
      setState(() {
        _totalScore = summary?.totalScore ?? 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 32),
              // Foto Profil - avatar kartun dalam bingkai lingkaran abu-abu tipis
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.grey[200],
                backgroundImage: user != null && File(user.photoPath).existsSync()
                    ? FileImage(File(user.photoPath)) as ImageProvider
                    : const AssetImage('assets/images/boni.png'),
              ),
              const SizedBox(height: 20),
              // Nama
              Text(
                user?.name ?? "Teman Boni",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0B57D0)),
              ),
              const SizedBox(height: 4),
              // ID user
              Text(
                "ID: $_userId",
                style: const TextStyle(fontSize: 14, color: Colors.black38),
              ),
              const SizedBox(height: 6),
              const Text(
                "Terus Belajar dan Semangat ya!",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 28),
              // Kartu Total Bintang
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF9E5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF1C100), width: 3),
                ),
                child: Row(
                  children: [
                    // Ikon bintang kuning dalam lingkaran
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1C100),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.star, color: Colors.white, size: 36),
                    ),
                    const SizedBox(width: 16),
                    // Teks
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Total Bintang",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF574400)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "$_totalScore",
                            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF574400)),
                          ),
                          Text(
                            "Kumpulkan bintang dengan rajin belajar!",
                            style: TextStyle(fontSize: 12, color: const Color(0xFF574400).withValues(alpha: 0.7)),
                          ),
                        ],
                      ),
                    ),
                    // Ikon speaker
                    const Icon(Icons.volume_up, color: Color(0xFF574400), size: 24),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // Tombol Keluar (pale pink pill)
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFDAD6),
                    foregroundColor: Colors.red[700],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    auth.logout();
                    Navigator.pushNamedAndRemoveUntil(context, '/Login2', (route) => false);
                  },
                  child: const Text(
                    "Keluar",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

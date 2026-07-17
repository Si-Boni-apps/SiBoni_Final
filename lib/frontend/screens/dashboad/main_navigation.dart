import 'package:flutter/material.dart';
import 'beranda.dart';
import 'profil.dart';
import 'Progres.dart';
import '../game/game.dart'; // Mundur satu folder untuk masuk ke folder game

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  MainNavigationState createState() => MainNavigationState();
}

class MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // 4 Menu Utama Navigasi Bawah (Sesuai dengan file di folder dashboard & game)
  final List<Widget> _children = [
    const Beranda(),
    const Game(),
    const Progres(),
    const Profil(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _children[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          backgroundColor: const Color(0xFFF1C100), // Kuning emas sesuai UI lu
          selectedItemColor: const Color(0xFF0041A2), // Biru gelap aktif
          unselectedItemColor: Colors.black54,
          type: BottomNavigationBarType.fixed, // Biar muat 4 menu lurus sejajar
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.sports_esports), label: 'Game'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progres'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}
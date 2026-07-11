import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class GamePuzzle extends StatefulWidget {
  const GamePuzzle({super.key});

  @override
  State<GamePuzzle> createState() => _GamePuzzleState();
}

class _GamePuzzleState extends State<GamePuzzle> {
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setPitch(1.4);       
    await _flutterTts.setSpeechRate(0.42);  
    
    // TTS HALAMAN UTAMA MENU PUZZLE
    await _flutterTts.speak("Pilih gambar yang kamu inginkan");
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Game Puzzle"),
        backgroundColor: const Color(0xFF0B57D0),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "Pilih gambar yang kamu inginkan",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                children: [
                  // Pilihan 1: Anak Cowok Menunjuk (Memicu Level 2)
                  _buildMenuPuzzleCard(
                    context,
                    // KEY WORD: TEMPAT MASUKIN GAMBAR UTUH ANAK COWOK (PREVIEW)
                    imageUrl: 'assets/images/boni.png', 
                    onTap: () => Navigator.pushNamed(context, '/GamePuzzle2'),
                  ),
                  const SizedBox(height: 20),
                  
                  // Pilihan 2: Buku Cerita (Memicu Level 3)
                  _buildMenuPuzzleCard(
                    context,
                    // KEY WORD: TEMPAT MASUKIN GAMBAR UTUH BUKU (PREVIEW)
                    imageUrl: 'assets/images/buku.png',
                    onTap: () => Navigator.pushNamed(context, '/GamePuzzle3'),
                  ),
                  const SizedBox(height: 2),
                  
                  // Pilihan 3: Anak Melukis (Memicu Level 4)
                  _buildMenuPuzzleCard(
                    context,
                    // KEY WORD: TEMPAT MASUKIN GAMBAR UTUH MELUKIS (PREVIEW)
                    imageUrl: 'assets/images/lukisan.png',
                    onTap: () => Navigator.pushNamed(context, '/GamePuzzle4'),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuPuzzleCard(BuildContext context, {required String imageUrl, required VoidCallback onTap}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[300]!, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Column(
        children: [
          Container(
            height: 140,
            width: 160,
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(15),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                imageUrl, 
                fit: BoxFit.cover, 
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.image, size: 40, color: Colors.grey);
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: onTap,
            child: Container(
              width: 130,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(color: const Color(0xFF0B57D0), borderRadius: BorderRadius.circular(20)),
              child: const Center(
                child: Text("MULAI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
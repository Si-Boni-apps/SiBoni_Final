import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class Game extends StatefulWidget {
  const Game({super.key});

  @override
  State<Game> createState() => GameState();
}

class GameState extends State<Game> {
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setPitch(1.4);
    await _flutterTts.setSpeechRate(0.5);
    await Future.delayed(const Duration(milliseconds: 500));
    await _flutterTts.speak("Pilih permainan yang kamu suka!");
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
        title: const Text("Pilih Permainan!"),
        backgroundColor: const Color(0xFF0B57D0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up, color: Colors.amber),
            onPressed: () {
              _flutterTts.stop();
              _flutterTts.speak("Pilih permainan yang kamu suka!");
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                "Pilih Permainan Dibawah Ini!",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),

              // Game 1: Menjodohkan
              buildGameCard(
                title: "Menjodohkan",
                color: const Color(0xFFCED9FF),
                borderColor: const Color(0xFFB2C5FF),
                imageAsset: "assets/images/menjodohkan.png",
                onTap: () =>
                    Navigator.pushNamed(context, '/GameMenjodohkan'),
              ),

              const SizedBox(height: 20),

              // Game 2: Susun Puzzle
              buildGameCard(
                title: "Susun Puzzle",
                color: const Color(0xFF91F6D3),
                borderColor: const Color(0xFF74D9B7),
                imageAsset: "assets/images/puzzle.png",
                onTap: () =>
                    Navigator.pushNamed(context, '/GamePuzzle'),
              ),

              const SizedBox(height: 20),

              // Game 3: Mewarnai
              buildGameCard(
                title: "Mewarnai",
                color: const Color(0xFFFFDAD6),
                borderColor: const Color.fromARGB(255, 249, 76, 73),
                imageAsset: "assets/images/mewarnai.png",
                onTap: () =>
                    Navigator.pushNamed(context, '/GameMewarnai'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildGameCard({
    required String title,
    required Color color,
    required Color borderColor,
    required String imageAsset,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(
          color: borderColor,
          width: 4,
        ),
        borderRadius: BorderRadius.circular(24),
        color: color,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Image.asset(
            imageAsset,
            height: 90,
            width: 90,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.extension,
                size: 80,
              );
            },
          ),
          const SizedBox(height: 10),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B2B2B),
            ),
          ),
          const SizedBox(height: 15),
          InkWell(
            onTap: onTap,
            child: Container(
              width: 160,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF0B57D0),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                  ),
                  SizedBox(width: 8),
                  Text(
                    "MULAI",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
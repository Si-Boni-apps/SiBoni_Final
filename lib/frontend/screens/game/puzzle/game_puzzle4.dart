import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../../../../backend/providers/auth_provider.dart';
import '../../../../backend/providers/game_provider.dart';

class GamePuzzle4 extends StatefulWidget {
  const GamePuzzle4({super.key});

  @override
  State<GamePuzzle4> createState() => _GamePuzzle4State();
}

class _GamePuzzle4State extends State<GamePuzzle4> {
  final FlutterTts _flutterTts = FlutterTts();

  final Map<String, bool> papanSelesai = {
    "slot_biru": false,
    "slot_amber": false,
    "slot_hijau": false,
    "slot_merah": false,
  };

  final String imgKiriAtas = 'assets/icons/lukisan1.png';
  final String imgKananAtas = 'assets/icons/lukisan4.png';
  final String imgKiriBawah = 'assets/icons/lukisan2.png';
  final String imgKananBawah = 'assets/icons/lukisan3.png';

  int _elapsedSeconds = 0;
  bool _gameComplete = false;

  @override
  void initState() {
    super.initState();
    _initTts();
    _startTimer();
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted || _gameComplete) return false;
      setState(() => _elapsedSeconds++);
      return true;
    });
  }

  void _initTts() async {
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setPitch(1.4);
    await _flutterTts.setSpeechRate(0.42);
    await _flutterTts.speak("Susun puzzle ini");
  }

  void _bicaraFeedback(bool isCorrect, String namaPotongan) async {
    await _flutterTts.stop();
    if (isCorrect) {
      await _flutterTts.speak("Luar biasa! $namaPotongan sudah benar!");
    } else {
      await _flutterTts.speak("Ayo coba lagi, kamu pasti bisa!");
    }
  }

  Future<void> _finishPuzzle() async {
    if (_gameComplete) return;
    _gameComplete = true;

    await _flutterTts.stop();
    await _flutterTts.speak("Hore! Semua puzzle sudah selesai kamu susun! Yuk, sekarang kita mewarnai!");

    final auth = context.read<AuthProvider>();
    final gameProvider = context.read<GameProvider>();
    if (auth.user != null) {
      await gameProvider.saveGameResult(
        userId: auth.user!.id,
        gameType: 'puzzle',
        durationSeconds: _elapsedSeconds,
      );
    }

    await Future.delayed(const Duration(milliseconds: 3000));
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/GameMewarnai');
    }
  }

  void _cekHalamanSelesai() {
    if (papanSelesai.values.every((element) => element == true)) {
      _finishPuzzle();
    }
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
        title: const Text("Susun Puzzle - Level 3"),
        backgroundColor: const Color(0xFF0B57D0),
        foregroundColor: Colors.white,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                "${_elapsedSeconds}s",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text("Susun puzzle ini", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Container(
                height: 160,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                child: GridView.count(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  padding: const EdgeInsets.all(10),
                  children: [
                    _buildDraggablePiece("slot_biru", imgKiriAtas, Colors.teal[100]!, "Lukis 1"),
                    _buildDraggablePiece("slot_amber", imgKananAtas, Colors.red[100]!, "Lukis 2"),
                    _buildDraggablePiece("slot_hijau", imgKiriBawah, Colors.cyan[100]!, "Lukis 3"),
                    _buildDraggablePiece("slot_merah", imgKananBawah, Colors.indigo[100]!, "Lukis 4"),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  children: [
                    _buildTargetBox("slot_biru", Colors.blue, imgKiriAtas, "Potongan satu"),
                    _buildTargetBox("slot_amber", Colors.amber, imgKananAtas, "Potongan dua"),
                    _buildTargetBox("slot_hijau", Colors.green, imgKiriBawah, "Potongan tiga"),
                    _buildTargetBox("slot_merah", Colors.red, imgKananBawah, "Potongan empat"),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4C84FF),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  _flutterTts.stop();
                  Navigator.pushReplacementNamed(context, '/GameMewarnai');
                },
                child: const Text("LANJUT MEWARNAI", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDraggablePiece(String id, String assetPath, Color fallbackColor, String label) {
    if (papanSelesai[id] == true) return const SizedBox.shrink();

    Widget pieceContent = Container(
      decoration: BoxDecoration(color: fallbackColor, borderRadius: BorderRadius.circular(10)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          errorBuilder: (c, e, s) => Center(child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
        ),
      ),
    );

    return Draggable<String>(
      data: id,
      feedback: SizedBox(
        width: 100,
        height: 100,
        child: Material(color: Colors.transparent, child: Opacity(opacity: 0.7, child: pieceContent)),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: pieceContent),
      child: pieceContent,
    );
  }

  Widget _buildTargetBox(String id, Color borderSideColor, String assetPath, String labelSuara) {
    bool isFilled = papanSelesai[id] ?? false;

    return DragTarget<String>(
      onAcceptWithDetails: (details) {
        if (details.data == id) {
          setState(() => papanSelesai[id] = true);
          _bicaraFeedback(true, labelSuara);
          _cekHalamanSelesai();
        } else {
          _bicaraFeedback(false, "");
        }
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: candidateData.isNotEmpty ? borderSideColor.withValues(alpha: 0.5) : borderSideColor,
              width: 3,
            ),
          ),
          child: isFilled
              ? ClipRRect(borderRadius: BorderRadius.circular(11), child: Image.asset(assetPath, fit: BoxFit.cover))
              : const Center(child: Icon(Icons.add, color: Colors.grey)),
        );
      },
    );
  }
}

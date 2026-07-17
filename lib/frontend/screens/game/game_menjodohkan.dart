import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../../../backend/providers/auth_provider.dart';
import '../../../backend/providers/game_provider.dart';

class GameMenjodohkan extends StatefulWidget {
  const GameMenjodohkan({super.key});

  @override
  GameMenjodohkanState createState() => GameMenjodohkanState();
}

class GameMenjodohkanState extends State<GameMenjodohkan> {
  final FlutterTts _flutterTts = FlutterTts();
  final Map<String, bool> score = {};
  int _elapsedSeconds = 0;
  bool _gameStarted = false;
  bool _gameComplete = false;

  final String _teksInstruksi = "Seret gambar di kiri, lalu lepaskan di gambar pasangannya yang cocok!";

  final List<Map<String, dynamic>> leftItems = [
    {"matchId": "kepala", "text": "Kepala", "asset": "assets/images/kepala.png"},
    {"matchId": "tangan", "text": "Tangan", "asset": "assets/images/tangan.png"},
    {"matchId": "kaki", "text": "Kaki", "asset": "assets/images/kaki.png"},
  ];

  final List<Map<String, dynamic>> rightItems = [
    {"matchId": "kepala", "text": "Kepala", "asset": "assets/images/kepala.png"},
    {"matchId": "tangan", "text": "Tangan", "asset": "assets/images/tangan.png"},
    {"matchId": "kaki", "text": "Kaki", "asset": "assets/images/kaki.png"},
  ];

  @override
  void initState() {
    super.initState();
    _initTts();
    _startTimer();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setPitch(1.4);
    await _flutterTts.setSpeechRate(0.42);
    await _flutterTts.speak(_teksInstruksi);
  }

  void _startTimer() {
    _gameStarted = true;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted || _gameComplete) return false;
      setState(() => _elapsedSeconds++);
      return true;
    });
  }

  void _bicaraFeedback(bool isCorrect, String namaBagian) async {
    await _flutterTts.stop();
    if (isCorrect) {
      await _flutterTts.speak("Hebat! Kamu benar, ini adalah $namaBagian.");
    } else {
      await _flutterTts.speak("Ayo coba lagi! Pasangannya kurang tepat.");
    }
  }

  Future<void> _finishGame() async {
    if (_gameComplete) return;
    _gameComplete = true;

    final auth = context.read<AuthProvider>();
    final gameProvider = context.read<GameProvider>();
    if (auth.user != null) {
      await gameProvider.saveGameResult(
        userId: auth.user!.id,
        gameType: 'menjodohkan',
        durationSeconds: _elapsedSeconds,
      );
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allMatched = leftItems.every((item) => score[item["matchId"]] == true);
    if (allMatched && _gameStarted && !_gameComplete) {
      Future.microtask(() => _finishGame());
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Game Menjodohkan"),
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
              Text(
                _teksInstruksi,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0B57D0)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              Expanded(
                child: ListView.builder(
                  itemCount: leftItems.length,
                  itemBuilder: (context, index) => _buildInteractiveRow(index),
                ),
              ),
              if (_gameComplete)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF43AA8B),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/Progres'),
                  child: const Text("Lihat Progres", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveRow(int index) {
    final leftItem = leftItems[index];
    final rightItem = rightItems[index];
    bool isLeftMatched = score[leftItem["matchId"]] ?? false;
    bool isRightMatched = score[rightItem["matchId"]] ?? false;
    double ukuranGambar = 95.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          SizedBox(
            width: 120,
            child: isLeftMatched
                ? Opacity(
                    opacity: 0.3,
                    child: Column(
                      children: [
                        Image.asset(leftItem["asset"], width: ukuranGambar, height: ukuranGambar, errorBuilder: (c, e, s) => const Icon(Icons.image, size: 50, color: Colors.green)),
                        Text(leftItem["text"], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                  )
                : Draggable<String>(
                    data: leftItem["matchId"],
                    feedback: Material(
                      color: Colors.transparent,
                      child: Opacity(
                        opacity: 0.9,
                        child: Column(
                          children: [
                            Image.asset(leftItem["asset"], width: ukuranGambar + 25, height: ukuranGambar + 25, errorBuilder: (c, e, s) => const Icon(Icons.image, size: 70)),
                            Text(leftItem["text"], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black, decoration: TextDecoration.none)),
                          ],
                        ),
                      ),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.3,
                      child: Column(
                        children: [
                          Image.asset(leftItem["asset"], width: ukuranGambar, height: ukuranGambar, errorBuilder: (c, e, s) => const Icon(Icons.image, size: 50)),
                          Text(leftItem["text"], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        Image.asset(leftItem["asset"], width: ukuranGambar, height: ukuranGambar, errorBuilder: (c, e, s) => const Icon(Icons.image, size: 50)),
                        const SizedBox(height: 5),
                        Text(leftItem["text"], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
          ),
          Row(
            children: [
              Container(width: 15, height: 15, decoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle)),
              Container(width: 25, height: 6, color: Colors.amber[200]),
              Container(width: 15, height: 15, decoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle)),
            ],
          ),
          DragTarget<String>(
            onAcceptWithDetails: (details) {
              if (details.data == rightItem["matchId"]) {
                setState(() => score[rightItem["matchId"]] = true);
                _bicaraFeedback(true, rightItem["text"]);
              } else {
                _bicaraFeedback(false, "");
              }
            },
            builder: (context, candidateData, rejectedData) {
              return Container(
                width: 120,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  border: Border.all(color: candidateData.isNotEmpty ? Colors.blue.withValues(alpha: 0.5) : Colors.transparent, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Image.asset(rightItem["asset"], width: ukuranGambar, height: ukuranGambar,
                        color: isRightMatched ? Colors.green : null,
                        colorBlendMode: isRightMatched ? BlendMode.srcIn : null,
                        errorBuilder: (c, e, s) => const Icon(Icons.image, size: 50)),
                    const SizedBox(height: 5),
                    Text(rightItem["text"],
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                            color: isRightMatched ? Colors.green : Colors.black),
                        textAlign: TextAlign.center),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

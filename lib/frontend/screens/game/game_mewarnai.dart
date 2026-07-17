import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../../../backend/providers/auth_provider.dart';
import '../../../backend/providers/game_provider.dart';

class GameMewarnai extends StatefulWidget {
  const GameMewarnai({super.key});

  @override
  GameMewarnaiState createState() => GameMewarnaiState();
}

class GameMewarnaiState extends State<GameMewarnai> {
  final FlutterTts _flutterTts = FlutterTts();

  final Color targetKotak = const Color(0xFFFFCA28);
  final Color targetSegitiga = const Color(0xFFE53935);
  final Color targetLingkaran = const Color(0xFF00796B);
  final Color targetBintang = const Color(0xFF0D47A1);

  Color warnaKotak = Colors.white;
  Color warnaSegitiga = Colors.white;
  Color warnaLingkaran = Colors.white;
  Color warnaBintang = Colors.white;
  Color warnaTerpilih = const Color(0xFFE53935);

  int _elapsedSeconds = 0;
  bool _gameComplete = false;

  final List<Color> paletWarna = [
    const Color(0xFFE53935),
    const Color(0xFFFFCA28),
    const Color(0xFF00796B),
    const Color(0xFF0D47A1),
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
    await _flutterTts.speak(
      "Yuk belajar mewarnai bentuk! Warnai kotak dengan warna kuning, segitiga dengan warna merah, bulat dengan warna hijau, dan bintang dengan warna biru!"
    );
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted || _gameComplete) return false;
      setState(() => _elapsedSeconds++);
      return true;
    });
  }

  void _prosesMewarnai(String namaBentuk, Color warnaTarget, Function onBenar) async {
    if (_gameComplete) return;
    await _flutterTts.stop();

    if (warnaTerpilih == warnaTarget) {
      setState(() => onBenar());
      await _flutterTts.speak("Hebat! Bentuk $namaBentuk sudah diwarnai dengan benar!");
      _checkComplete();
    } else {
      String petunjukArah = "";
      if (warnaTarget == const Color(0xFFFFCA28)) {
        petunjukArah = "Warna kuning ada di lingkaran nomor dua dari kiri.";
      } else if (warnaTarget == const Color(0xFFE53935)) {
        petunjukArah = "Warna merah ada di pilihan paling kiri, lingkaran nomor satu.";
      } else if (warnaTarget == const Color(0xFF00796B)) {
        petunjukArah = "Warna hijau ada di lingkaran nomor tiga dari kiri.";
      } else if (warnaTarget == const Color(0xFF0D47A1)) {
        petunjukArah = "Warna biru ada di pilihan paling kanan, lingkaran nomor empat.";
      }
      await _flutterTts.speak("Ups, warnanya belum tepat untuk bentuk $namaBentuk. $petunjukArah");
    }
  }

  Future<void> _checkComplete() async {
    if (_isSemuaBenar()) {
      _gameComplete = true;
      final auth = context.read<AuthProvider>();
      final gameProvider = context.read<GameProvider>();
      if (auth.user != null) {
        await gameProvider.saveGameResult(
          userId: auth.user!.id,
          gameType: 'mewarnai',
          durationSeconds: _elapsedSeconds,
        );
      }
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) Navigator.pushReplacementNamed(context, '/MainNavigation');
    }
  }

  bool _isSemuaBenar() {
    return warnaKotak == targetKotak &&
        warnaSegitiga == targetSegitiga &&
        warnaLingkaran == targetLingkaran &&
        warnaBintang == targetBintang;
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8EAF6),
      appBar: AppBar(
        title: const Text("Game Mewarnai Bentuk"),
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
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: const Color(0xFFB0BEC5), width: 3),
                ),
                child: const Text(
                  "Pilih warna dan sentuh bentuknya!",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1)),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Center(
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    padding: const EdgeInsets.all(10),
                    children: [
                      GestureDetector(
                        onTap: () => _prosesMewarnai("Kotak", targetKotak, () => warnaKotak = targetKotak),
                        child: _buildItemBentuk(warnaKotak, Icons.square, "Kotak\n(Kuning)"),
                      ),
                      GestureDetector(
                        onTap: () => _prosesMewarnai("Segitiga", targetSegitiga, () => warnaSegitiga = targetSegitiga),
                        child: _buildItemBentuk(warnaSegitiga, Icons.change_history, "Segitiga\n(Merah)"),
                      ),
                      GestureDetector(
                        onTap: () => _prosesMewarnai("Bulat", targetLingkaran, () => warnaLingkaran = targetLingkaran),
                        child: _buildItemBentuk(warnaLingkaran, Icons.circle, "Bulat\n(Hijau)", isCircle: true),
                      ),
                      GestureDetector(
                        onTap: () => _prosesMewarnai("Bintang", targetBintang, () => warnaBintang = targetBintang),
                        child: _buildItemBentuk(warnaBintang, Icons.star, "Bintang\n(Biru)"),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: const Color(0xFFB0BEC5), width: 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: paletWarna.map((color) {
                    bool isSelected = warnaTerpilih == color;
                    return GestureDetector(
                      onTap: () => setState(() => warnaTerpilih = color),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.black87 : Colors.grey[300]!,
                            width: isSelected ? 4 : 2,
                          ),
                          boxShadow: isSelected
                              ? [const BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))]
                              : [],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              if (!_gameComplete)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 4,
                  ),
                  onPressed: () async {
                    await _flutterTts.speak("Ayo warnai semua bentuk dulu ya!");
                  },
                  child: const Text("Warnai semua bentuk!", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemBentuk(Color warnaBentuk, IconData icon, String teksPetunjuk, {bool isCircle = false}) {
    return Container(
      decoration: BoxDecoration(
        color: warnaBentuk,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF212121), width: 3.5),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 65, color: warnaBentuk == Colors.white ? Colors.grey[700] : Colors.white),
            const SizedBox(height: 4),
            if (warnaBentuk == Colors.white)
              Text(teksPetunjuk,
                  style: TextStyle(color: Colors.grey[800], fontSize: 13, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

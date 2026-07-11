import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TubuhkuRahasiaku2 extends StatefulWidget {
  const TubuhkuRahasiaku2({super.key});

  @override
  TubuhkuRahasiaku2State createState() => TubuhkuRahasiaku2State();
}

class TubuhkuRahasiaku2State extends State<TubuhkuRahasiaku2> {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false; // Flag pelacak agar tidak macet saat transisi halaman

  // Teks materi yang akan otomatis dibaca saat halaman terbuka
  final String _textMateri =
      "Ingat Rahasia Ini! Bagian tubuh yang tertutup baju dalam tidak boleh dilihat atau disentuh sembarangan orang, ya!";

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setPitch(1.4); // Suara imut anak kecil
    await _flutterTts.setSpeechRate(0.42); // Tempo pelan biar jelas bagi ABK

    // Set handler untuk memastikan state mendeteksi audio benar-benar jalan
    _flutterTts.setStartHandler(() {
      if (mounted) {
        setState(() {
          _isSpeaking = true;
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startSpeechLoop();
    });
  }

  // Fungsi memaksa suara keluar tanpa harus nunggu layar diusap/di-scroll
  void _startSpeechLoop() async {
    // Jeda 600ms sampai animasi halaman perpindahan selesai sempurna
    await Future.delayed(const Duration(milliseconds: 600));
    
    int tumpukanCoba = 0;
    while (!_isSpeaking && tumpukanCoba < 3 && mounted) {
      await _flutterTts.stop();
      var result = await _flutterTts.speak(_textMateri);
      
      if (result == 1) {
        // Beri jeda deteksi jika engine TTS merespons dengan baik
        await Future.delayed(const Duration(milliseconds: 800));
      } else {
        await Future.delayed(const Duration(milliseconds: 400));
      }
      tumpukanCoba++;
    }
  }

  @override
  void dispose() {
    _flutterTts.stop(); // Matikan audio saat pindah atau keluar halaman
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _flutterTts.stop(); // Amankan audio pas di-back ke halaman sebelumnya
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B57D0),
          foregroundColor: Colors.white,
          title: const Text("Sentuhan Aman & Tidak Aman"),
          elevation: 0,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // =========================================================
                // TAMPILAN MATERI ATAS
                // =========================================================
                const Text(
                  "Ingat Rahasia Ini!",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Bagian tubuh yang tertutup baju dalam tidak boleh dilihat atau disentuh sembarangan orang, ya!",
                  style: TextStyle(fontSize: 18, height: 1.4),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),

                // =========================================================
                // CARD 1: LIHAT ANIMASI TUBUHKU (Warna Hijau Sesuai Gambar)
                // =========================================================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9), 
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFA5D6A7), 
                      width: 3,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 140,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00695C), 
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.accessibility_new, 
                          color: Color(0xFFA5D6A7),
                          size: 70,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        "Animasi Tubuhku",
                        style: TextStyle(
                          color: Color(0xFF004D40),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      InkWell(
                        onTap: () {
                          _flutterTts.stop();
                          Navigator.pushNamed(context, '/BodyAnimasi');
                        },
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00695C),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.play_circle, color: Colors.white, size: 24),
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
                ),

                const SizedBox(height: 25),

                // =========================================================
                // CARD 2: VIDEO ANIMASI (Warna Biru Sesuai Gambar)
                // =========================================================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EAF6), 
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFC5CAE9), 
                      width: 3,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 140,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D47A1), 
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.movie_creation_rounded, 
                          color: Color(0xFF9FA8DA),
                          size: 70,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        "Video Animasi",
                        style: TextStyle(
                          color: Color(0xFF1A237E),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      InkWell(
                        onTap: () {
                          _flutterTts.stop();
                          Navigator.pushNamed(context, '/VidioAnimasi');
                        },
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D47A1),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.play_circle, color: Colors.white, size: 24),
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
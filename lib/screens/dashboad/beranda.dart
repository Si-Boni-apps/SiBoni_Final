import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  BerandaState createState() => BerandaState();
}

class BerandaState extends State<Beranda> {
  final FlutterTts _flutterTts = FlutterTts();

  // Teks deskripsi perkenalan panjang, jelas, dan ramah untuk anak berkebutuhan khusus (ABK)
  final String _textPerkenalan =
      "Halo Teman-teman! Selamat datang di Sahabat Boni. "
      "Di sini, kita akan belajar hal yang sangat penting, yaitu mengenal anggota tubuh kita dan cara menjaganya dengan aman. "
      "Selain belajar materi yang seru, kamu juga bisa bermain game edukasi yang asyik seperti menjodohkan gambar, menyusun puzzle, dan mewarnai! "
      "Yuk, kita mulai petualangan belajar kita sekarang!";

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setPitch(1.4); // Suara imut anak kecil
    await _flutterTts.setSpeechRate(0.42); // Tempo pelan biar jelas bagi ABK

    // Suara otomatis berbunyi langsung saat halaman terbuka pertama kali
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speak();
    });
  }

  Future<void> _speak() async {
    await _flutterTts.stop();
    await Future.delayed(const Duration(milliseconds: 200)); // Delay aman agar engine siap
    await _flutterTts.speak(_textPerkenalan);
  }

  @override
  void dispose() {
    _flutterTts.stop(); // Matikan audio agar tidak bocor kalau berpindah screen
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, top: 25, bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // =========================================================
                    // 1. ALUR PERKENALAN (BERSIH TANPA IKON SPEAKER)
                    // =========================================================
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B57D0),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Halo Teman!",
                            style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _textPerkenalan,
                            style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),
                    const Text(
                      "Pilih Menu Belajar & Bermain:",
                      style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),

                    // =========================================================
                    // 2. CARD MATERI (FIKS KONSISTENSI SUARA RE-OPEN)
                    // =========================================================
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFF1C100), width: 4),
                        borderRadius: BorderRadius.circular(32),
                        color: const Color(0xFFFFF9E5),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.asset(
                              "assets/images/Beranda.png",
                              fit: BoxFit.fill,
                              height: 180,
                              width: double.infinity,
                            ),
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            "Tubuhku Rahasiaku",
                            style: TextStyle(color: Color(0xFF574400), fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 15),
                          InkWell(
                            onTap: () {
                              _flutterTts.stop(); // Matikan audio beranda saat masuk materi
                              
                              // FIKS: Tambahkan .then() agar saat di-back dari halaman materi, suara Beranda dipicu ulang!
                              Navigator.pushNamed(context, '/TubuhkuRahasiaku').then((_) {
                                _speak(); 
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF0041A2),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.play_circle_filled, color: Colors.white, size: 26),
                                  SizedBox(width: 10),
                                  Text(
                                    "MULAI",
                                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // =========================================================
                    // 3. MENU GAME
                    // =========================================================
                    InkWell(
                      onTap: () {
                        _flutterTts.stop(); 
                        Navigator.pushNamed(context, '/Game').then((_) {
                          _speak(); // FIKS: Pemicu suara beranda kembali setelah main game
                        });
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 4))
                          ],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.sports_esports, color: Colors.white, size: 26),
                            SizedBox(width: 12),
                            Text(
                              "Buka Menu Game Edukasi",
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
    );
  }
}
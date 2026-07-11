import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart'; 

class TubuhkuRahasiaku extends StatefulWidget {
  const TubuhkuRahasiaku({super.key});

  @override
  TubuhkuRahasiakuState createState() => TubuhkuRahasiakuState();
}

class TubuhkuRahasiakuState extends State<TubuhkuRahasiaku> {
  final FlutterTts _flutterTts = FlutterTts();

  final String _textMateri = 
      "Halo Teman! Setiap orang memiliki tubuh yang sangat berharga. "
      "Yuk, kita pelajari bersama bagian tubuh mana saja yang boleh disentuh orang lain dan bagian mana yang tidak boleh disentuh!";

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("id-ID"); 
    await _flutterTts.setPitch(1.4);       
    await _flutterTts.setSpeechRate(0.42);  
    await _speak();
  }

  Future<void> _speak() async {
    await _flutterTts.stop(); 
    await Future.delayed(const Duration(milliseconds: 800));
    await _flutterTts.speak(_textMateri);
  }

  @override
  void dispose() {
    _flutterTts.stop(); // Menghentikan audio secara aman saat widget dihancurkan
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // FIKS TOTAL: Bungkus Scaffold dengan PopScope untuk mematikan suara materi saat di-BACK
    return PopScope(
      canPop: true, // Tetap izinkan user melakukan pop halaman
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _flutterTts.stop(); // Matikan audio materi saat ini secara paksa sewaktu back ditekan
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text("Tubuhku Rahasiaku"),
          backgroundColor: const Color(0xFF0B57D0),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. JUDUL MATERI UTAMA
                const Text(
                  "Mengenal Anggota Tubuh",
                  style: TextStyle(color: Color(0xFF0B57D0), fontSize: 28, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),

                // 2. KONTEN TENGAH
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 4, 
                        child: Image.asset(
                          "assets/images/helotubuhku.png",
                          fit: BoxFit.contain, 
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(20)),
                              child: const Icon(Icons.person, size: 60, color: Color(0xFF0B57D0)),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        flex: 5, 
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            double fontSizeDeskripsi = constraints.maxHeight * 0.055;
                            if (fontSizeDeskripsi < 14) fontSizeDeskripsi = 14;
                            if (fontSizeDeskripsi > 18) fontSizeDeskripsi = 18;

                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF9E5), 
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: const Color(0xFFF1C100), width: 3),
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Halo Teman!",
                                      style: TextStyle(color: const Color(0xFF574400), fontSize: fontSizeDeskripsi + 4, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _textMateri,
                                      style: TextStyle(color: Colors.black87, fontSize: fontSizeDeskripsi, height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // 3. TOMBOL NAVIGASI LANJUT
                InkWell(
                  onTap: () {
                    _flutterTts.stop(); 
                    Navigator.pushNamed(context, '/TubuhkuRahasiaku2').then((_) {
                      _speak(); // Kalau balik dari materi 2, materi 1 ini bunyi lagi kawan
                    });
                  },
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B57D0),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text("LANJUT BELAJAR", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward, color: Colors.white),
                      ],
                    ),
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
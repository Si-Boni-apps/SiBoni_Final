import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../../../backend/providers/auth_provider.dart';
import '../../../backend/providers/game_provider.dart';

class BodyAnimasi extends StatefulWidget {
  const BodyAnimasi({super.key});

  @override
  BodyAnimasiState createState() => BodyAnimasiState();
}

class BodyAnimasiState extends State<BodyAnimasi> {
  final FlutterTts _flutterTts = FlutterTts();
  bool isTampakDepan = true;
  String bagianDitekan = "";
  String pesanEdukasi = "Yuk, belajar bagian tubuh dan sentuh!";
  bool _learningSaved = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setPitch(1.4);
    await _flutterTts.setSpeechRate(0.42);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speak(pesanEdukasi);
    });
  }

  Future<void> _speak(String text) async {
    await _flutterTts.stop();
    String cleanText = text.replaceAll("🔴", "").replaceAll("🟢", "");
    await _flutterTts.speak(cleanText);
  }

  void prosesSentuhan(String bagian, bool isSensitif) {
    setState(() {
      bagianDitekan = bagian;
      if (isSensitif) {
        pesanEdukasi = "🔴 Area $bagian TIDAK BOLEH disentuh sembarangan orang! Katakan TIDAK atau lapor orang tua!";
      } else {
        pesanEdukasi = "🟢 Area $bagian adalah sentuhan aman";
      }
    });
    _speak(pesanEdukasi);
    _saveLearningProgress();
  }

  Future<void> _saveLearningProgress() async {
    if (_learningSaved) return;
    _learningSaved = true;

    final auth = context.read<AuthProvider>();
    final gameProvider = context.read<GameProvider>();
    if (auth.user != null) {
      await gameProvider.saveGameResult(
        userId: auth.user!.id,
        gameType: 'body_animasi',
        durationSeconds: 0,
      );
    }
  }

  Widget buildSensorArea({
    required double top,
    double? left,
    double? right,
    required double width,
    required double height,
    required String bagian,
    required bool isSensitif,
  }) {
    final bool isCurrentSelected = (bagianDitekan == bagian);
    Color areaColor = Colors.black.withValues(alpha: 0.12);
    Color borderColor = Colors.black.withValues(alpha: 0.2);

    if (isCurrentSelected) {
      areaColor = isSensitif
          ? Colors.red.withValues(alpha: 0.4)
          : Colors.green.withValues(alpha: 0.4);
      borderColor = isSensitif ? Colors.red : Colors.green;
    }

    return Positioned(
      top: top,
      left: left,
      right: right,
      width: width,
      height: height,
      child: GestureDetector(
        onTap: () => prosesSentuhan(bagian, isSensitif),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: areaColor,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.all(Radius.elliptical(width / 2, height / 2)),
            border: Border.all(color: borderColor, width: isCurrentSelected ? 2.5 : 1.5),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _flutterTts.stop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text("Tubuh"),
          backgroundColor: const Color(0xFF0B57D0),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.volume_up, color: Colors.amber),
              onPressed: () => _speak(pesanEdukasi),
            ),
            const SizedBox(width: 10),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBC02D),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Yuk belajar bagian tubuh dan sentuh!",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isTampakDepan ? "Melihat: Tampak Depan" : "Melihat: Tampak Belakang",
                    style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    height: 400,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.asset(
                          isTampakDepan
                              ? 'assets/images/karakter_dari_depan.png'
                              : 'assets/images/karakter_dari_belakang.png',
                          height: 400,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.accessibility_new_rounded,
                              size: 250,
                              color: Colors.blue[200],
                            );
                          },
                        ),
                        if (isTampakDepan) ...[
                          buildSensorArea(top: 45, width: 80, height: 25, bagian: "Dahi Kepala", isSensitif: false),
                          buildSensorArea(top: 88, left: 135, width: 30, height: 25, bagian: "Pipi Kanan", isSensitif: false),
                          buildSensorArea(top: 88, right: 135, width: 30, height: 25, bagian: "Pipi Kiri", isSensitif: false),
                          buildSensorArea(top: 100, width: 30, height: 22, bagian: "Mulut", isSensitif: true),
                          buildSensorArea(top: 127, width: 30, height: 20, bagian: "Leher", isSensitif: false),
                          buildSensorArea(top: 148, width: 70, height: 45, bagian: "Dada", isSensitif: true),
                          buildSensorArea(top: 220, left: 105, width: 35, height: 35, bagian: "Tangan Kanan", isSensitif: false),
                          buildSensorArea(top: 220, right: 105, width: 35, height: 35, bagian: "Tangan Kiri", isSensitif: false),
                          buildSensorArea(top: 230, width: 45, height: 45, bagian: "Kemaluan", isSensitif: true),
                          buildSensorArea(top: 310, left: 130, width: 40, height: 50, bagian: "Kaki Kanan", isSensitif: false),
                          buildSensorArea(top: 310, right: 130, width: 40, height: 50, bagian: "Kaki Kiri", isSensitif: false),
                        ] else ...[
                          buildSensorArea(top: 25, width: 85, height: 30, bagian: "Kepala Belakang", isSensitif: false),
                          buildSensorArea(top: 105, width: 35, height: 20, bagian: "Leher Belakang", isSensitif: false),
                          buildSensorArea(top: 135, width: 80, height: 40, bagian: "Punggung", isSensitif: false),
                          buildSensorArea(top: 229, width: 90, height: 45, bagian: "Pantat", isSensitif: true),
                          buildSensorArea(top: 300, left: 140, width: 30, height: 45, bagian: "Betis Kanan", isSensitif: false),
                          buildSensorArea(top: 300, right: 140, width: 30, height: 45, bagian: "Betis Kiri", isSensitif: false),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        isTampakDepan = !isTampakDepan;
                        bagianDitekan = "";
                        pesanEdukasi = "Yuk, belajar bagian tubuh dan sentuh!";
                      });
                      _speak(pesanEdukasi);
                    },
                    icon: const Icon(Icons.rotate_right_rounded),
                    label: Text(isTampakDepan ? "Putar ke Belakang" : "Putar ke Depan"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0B57D0),
                      side: const BorderSide(color: Color(0xFF0B57D0), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bagianDitekan == ""
                          ? Colors.white
                          : (pesanEdukasi.contains("🔴")
                              ? Colors.red.withValues(alpha: 0.05)
                              : Colors.green.withValues(alpha: 0.05)),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: bagianDitekan == ""
                            ? Colors.grey[300]!
                            : (pesanEdukasi.contains("🔴") ? Colors.red : Colors.green),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      pesanEdukasi,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, height: 1.4, color: Colors.black87),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      elevation: 2,
                    ),
                    onPressed: () {
                      _flutterTts.stop();
                      Navigator.pushNamed(context, '/Game');
                    },
                    child: const Text(
                      "Ayo Uji Pemahamanmu Lewat Game!",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

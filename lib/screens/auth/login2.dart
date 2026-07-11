import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class Login2 extends StatefulWidget {
  const Login2({super.key});

  @override
  Login2State createState() => Login2State();
}

class Login2State extends State<Login2> {
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _speakWelcomeMessage();
  }

  Future<void> _speakWelcomeMessage() async {
    await Future.delayed(const Duration(seconds: 1));
    await _flutterTts.setLanguage("id-ID");
    bool isCurrentLanguageInstalled = await _flutterTts.isLanguageInstalled("id-ID");
    if (isCurrentLanguageInstalled) {
      await _flutterTts.setPitch(1.4);
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.speak("Hai Teman! Selamat Datang di Sahabat Boni!");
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
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: SizedBox.expand(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              child: Column(
                children: [
                  const Text(
                    "Hai Teman!",
                    style: TextStyle(color: Color(0xFF0B57D0), fontSize: 48, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Selamat Datang di Sahabat Boni!",
                    style: TextStyle(color: Color(0xFF0B57D0), fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    height: 400, 
                    width: 400,
                    child: Transform.scale(
                      scale: 2.3, 
                      child: Image.asset(
                        "assets/icons/logo.png",
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, '/Login');
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF0B57D0), width: 5),
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFF0B57D0).withValues(alpha: 0.8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 40),
                      child: const Text(
                        "Ayo Masuk!",
                        style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 32, fontWeight: FontWeight.bold),
                      ),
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
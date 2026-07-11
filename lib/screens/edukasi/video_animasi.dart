import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoAnimasi extends StatefulWidget {
  const VideoAnimasi({super.key});

  @override
  State<VideoAnimasi> createState() => _VideoAnimasiState();
}

class _VideoAnimasiState extends State<VideoAnimasi> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    // Inisialisasi video dari assets
    _controller = VideoPlayerController.asset('lib/assets/videos/video_boni.mp4')
      ..initialize().then((_) {
        setState(() {
          _isInitialized = true;
        });
      }).catchError((error) {
        setState(() {
          _errorMessage = "Gagal memuat video: Pastikan file video_boni.mp4 ada di folder assets.";
        });
        print("VideoPlayer Error: $error");
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Video Edukasi Boni"),
        backgroundColor: const Color(0xFF0B57D0),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ================= AREA VIDEO PLAYER =================
              if (_errorMessage.isNotEmpty)
                Container(
                  height: 200,
                  width: double.infinity,
                  color: Colors.black87,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(15),
                  child: Text(_errorMessage, style: const TextStyle(color: Colors.white), textAlign: TextAlign.center),
                )
              else
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: AspectRatio(
                      aspectRatio: _isInitialized ? _controller.value.aspectRatio : 16 / 9,
                      child: _isInitialized
                          ? Stack(
                              alignment: Alignment.center,
                              children: [
                                // Layer 1: Layar Videonya
                                VideoPlayer(_controller),
                                
                                // Layer 2: Tombol Play/Pause Transparan Penuh (Biar gampang dipencet anak-anak)
                                Positioned.fill(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      setState(() {
                                        _controller.value.isPlaying
                                            ? _controller.pause()
                                            : _controller.play();
                                      });
                                    },
                                    child: Center(
                                      child: AnimatedOpacity(
                                        opacity: _controller.value.isPlaying ? 0.0 : 1.0,
                                        duration: const Duration(milliseconds: 300),
                                        child: Container(
                                          height: 70,
                                          width: 70,
                                          decoration: BoxDecoration(
                                            color: Colors.black54.withValues(alpha: 0.5), // Sudah diperbaiki di sini
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white24, width: 2),
                                          ),
                                          child: Icon(
                                            _controller.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                            color: Colors.white,
                                            size: 45,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(color: Colors.white),
                                  SizedBox(height: 10),
                                  Text("Menyiapkan Video...", style: TextStyle(color: Colors.white70)),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
              
              const SizedBox(height: 15),
              
              const Text(
                "Episode 1: Boni Menjaga Diri",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              
              const SizedBox(height: 5),
              
              const Text(
                "Ayo tonton kisah Boni belajar mengenali tubuhnya dan cara menjaganya dari sentuhan tidak aman!",
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),
              
              const SizedBox(height: 40),
              
              // Tombol Lanjut ke Eksplorasi Tubuh
              ButtonTheme(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B57D0), 
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/BodyAnimasi'),
                  icon: const Icon(Icons.accessibility_new),
                  label: const Text("Ayo Eksplorasi Tubuh Boni!", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
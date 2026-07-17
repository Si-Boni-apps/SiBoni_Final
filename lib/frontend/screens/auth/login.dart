import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'login_berhasil.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  LoginState createState() => LoginState();
}

class LoginState extends State<Login> {
  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;
  final FlutterTts _flutterTts = FlutterTts();
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableTracking: false,
      performanceMode: FaceDetectorMode.fast,
    ),
  );

  bool _isFaceDetected = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _speakWelcomeMessage();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      _initializeControllerFuture = _cameraController!.initialize();
      _initializeControllerFuture!.then((_) {
        if (mounted) setState(() {});
        _startFaceDetectionLoop();
      });
    } catch (e) {
      print("Gagal menginisialisasi kamera: $e");
    }
  }

  Future<void> _startFaceDetectionLoop() async {
    while (mounted && _cameraController != null && _cameraController!.value.isInitialized) {
      await Future.delayed(const Duration(seconds: 1));
      if (_isProcessing) continue;

      try {
        _isProcessing = true;
        final XFile file = await _cameraController!.takePicture();
        final inputImage = InputImage.fromFilePath(file.path);
        final List<Face> faces = await _faceDetector.processImage(inputImage);

        if (mounted) {
          setState(() {
            _isFaceDetected = faces.isNotEmpty;
          });
        }
      } catch (e) {
        print("Mencari wajah...");
      } finally {
        _isProcessing = false;
      }
    }
  }

  Future<void> _speakWelcomeMessage() async {
    await Future.delayed(const Duration(milliseconds: 600));
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setPitch(1.4);
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.speak("Teman Boni! Ayo arahkan kameranya ke mukamu, lalu ambil foto untuk masuk.");
  }

  Future<void> _speakAlertNoFace() async {
    await _flutterTts.stop();
    await _flutterTts.speak("Wah, wajah Teman Boni belum kelihatan. Ayo paskan ke kamera!");
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B57D0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: Column(
            children: [
              const Text(
                "Teman Boni!",
                style: TextStyle(color: Color(0xFFF8F9FA), fontSize: 48, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                "Ayo ambil fotomu\nuntuk masuk.",
                style: TextStyle(color: Color(0xFFF8F9FA), fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 35),
              Center(
                child: Container(
                  width: 280,
                  height: 340,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    border: Border.all(
                      color: _isFaceDetected ? Colors.greenAccent : Colors.white.withValues(alpha: 0.2),
                      width: 3,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: FutureBuilder<void>(
                    future: _initializeControllerFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done && _cameraController != null) {
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: _cameraController!.value.previewSize?.height ?? 1080,
                                height: _cameraController!.value.previewSize?.width ?? 1920,
                                child: Transform.flip(
                                  flipX: true,
                                  child: CameraPreview(_cameraController!),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: _isFaceDetected
                                        ? Colors.greenAccent.withValues(alpha: 0.6)
                                        : const Color(0xFFFDCC16).withValues(alpha: 0.4),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      } else {
                        return const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFDCC16)),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 40),
              InkWell(
                onTap: () async {
                  if (_cameraController != null && _cameraController!.value.isInitialized) {
                    if (!_isFaceDetected) {
                      _speakAlertNoFace();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Wajah belum pas! Paskan wajahmu ke kamera."),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    try {
                      final image = await _cameraController!.takePicture();
                      print("Foto final disimpan di: ${image.path}");

                      if (mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LoginBerhasil(
                              imagePath: image.path,
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      print("Gagal mengambil foto: $e");
                    }
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9999),
                    color: _isFaceDetected ? const Color(0xFFFDCC16) : const Color(0xFFFDCC16).withValues(alpha: 0.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFDCC16).withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 25),
                  child: const Center(
                    child: Text(
                      "AMBIL FOTO UNTUK MASUK",
                      style: TextStyle(color: Color(0xFF6E5700), fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

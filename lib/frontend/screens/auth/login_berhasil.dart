import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../backend/providers/auth_provider.dart';

class LoginBerhasil extends StatefulWidget {
  final String? imagePath;

  const LoginBerhasil({super.key, this.imagePath});

  @override
  LoginBerhasilState createState() => LoginBerhasilState();
}

class LoginBerhasilState extends State<LoginBerhasil> {
  bool _saving = true;
  String _userId = '';

  String _generateId() {
    final random = DateTime.now().microsecondsSinceEpoch % 100000;
    return 'ABK-${random.toString().padLeft(5, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _saveUser();
  }

  Future<void> _saveUser() async {
    final imagePath = widget.imagePath;
    if (imagePath != null && imagePath.isNotEmpty) {
      final id = _generateId();
      await context.read<AuthProvider>().login(id, id, imagePath);
      _userId = id;
    }
    if (mounted) {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B57D0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(26),
            child: _saving
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 20),
                      Text(
                        "Menyimpan data...",
                        style: TextStyle(color: Colors.white70, fontSize: 18),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "YEYY!",
                        style: TextStyle(color: Color(0xFFF8F9FA), fontSize: 48, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: widget.imagePath != null && widget.imagePath!.isNotEmpty
                            ? Image.file(
                                File(widget.imagePath!),
                                fit: BoxFit.cover,
                              )
                            : const Center(
                                child: Icon(Icons.person, size: 80, color: Colors.white),
                              ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "ID: $_userId",
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 40),
                      InkWell(
                        onTap: () {
                          Navigator.pushReplacementNamed(context, '/MainNavigation');
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9999),
                            color: const Color(0xFF43AA8B),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
                          child: const Text(
                            "MASUK KE BERANDA",
                            style: TextStyle(color: Color(0xFFF8F9FA), fontSize: 22, fontWeight: FontWeight.bold),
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

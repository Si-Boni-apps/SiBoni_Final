import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../backend/providers/auth_provider.dart';
import '../../../backend/providers/game_provider.dart';
import '../../../backend/providers/progress_provider.dart';
import '../../../backend/models/progress_model.dart';

class Progres extends StatefulWidget {
  const Progres({super.key});

  @override
  ProgresState createState() => ProgresState();
}

class ProgresState extends State<Progres> {
  ProgressSummary? _summary;
  bool _loading = true;
  bool _authenticated = false;
  final TextEditingController _passwordCtrl = TextEditingController();

  int _bodyCount = 0;
  int _videoCount = 0;
  int _bestPuzzle = 0;
  int _bestMenjodohkan = 0;
  int _bestMewarnai = 0;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    final progressProvider = context.read<ProgressProvider>();
    final sessions = await progressProvider.getUserSessions(user.id);
    final summary = await progressProvider.getUserSummary(user.id);

    _bodyCount = sessions.where((s) => s.gameType == 'body_animasi').length;
    _videoCount = sessions.where((s) => s.gameType == 'video').length;
    _bestPuzzle = sessions.where((s) => s.gameType == 'puzzle').fold<int>(0, (m, s) => s.score > m ? s.score : m);
    _bestMenjodohkan = sessions.where((s) => s.gameType == 'menjodohkan').fold<int>(0, (m, s) => s.score > m ? s.score : m);
    _bestMewarnai = sessions.where((s) => s.gameType == 'mewarnai').fold<int>(0, (m, s) => s.score > m ? s.score : m);

    if (mounted) {
      setState(() {
        _summary = summary;
        _loading = false;
      });
    }
  }

  Future<void> _exportExcel() async {
    try {
      final progressProvider = context.read<ProgressProvider>();
      final path = await progressProvider.exportAllToExcel();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("File Excel tersimpan di: $path"),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal export: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _handlePassword() {
    final provider = context.read<ProgressProvider>();
    if (provider.verifyParentPassword(_passwordCtrl.text)) {
      setState(() => _authenticated = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password salah!"), backgroundColor: Colors.red),
      );
    }
  }

  int _scoreToStars(int score) {
    if (score >= 85) return 5;
    if (score >= 65) return 4;
    if (score >= 45) return 3;
    if (score >= 25) return 2;
    if (score > 0) return 1;
    return 0;
  }

  Widget _starRow(int filled) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < filled ? Icons.star : Icons.star_border,
          color: i < filled ? Colors.amber : Colors.grey[300],
          size: 18,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _authenticated
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF0B57D0)),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                "Progres Belajar",
                style: TextStyle(color: Color(0xFF0B57D0), fontSize: 20, fontWeight: FontWeight.bold),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.file_download, color: Color(0xFF0B57D0), size: 26),
                  onPressed: () => _showExportDialog(),
                  tooltip: 'Export Nilai Semua Siswa',
                ),
              ],
            )
          : AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF0B57D0)),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                "Progres Belajar",
                style: TextStyle(color: Color(0xFF0B57D0), fontSize: 20, fontWeight: FontWeight.bold),
              ),
              centerTitle: true,
            ),
      body: !_authenticated
          ? _buildPasswordGate()
          : _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    children: [
                      _buildBintangCard(),
                      const SizedBox(height: 16),
                      _buildTopikCard(),
                      const SizedBox(height: 16),
                      _buildVideoCard(),
                      const SizedBox(height: 16),
                      _buildGameCard(gameProvider),
                      const SizedBox(height: 24),
                      _buildMainLagiButton(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _buildPasswordGate() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 64, color: Color(0xFF0B57D0)),
            const SizedBox(height: 20),
            const Text(
              "Progres Belajar",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0B57D0)),
            ),
            const SizedBox(height: 8),
            const Text(
              "Masukkan password untuk melihat\nprogres belajar anak",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF0B57D0), width: 2),
              ),
              child: TextField(
                controller: _passwordCtrl,
                obscureText: true,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  hintText: "Password",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0B57D0),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: _handlePassword,
                child: const Text("Buka", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBintangCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1C100), width: 3),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFF1C100),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.star, color: Colors.white, size: 36),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Total Bintang",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF574400)),
                ),
                const SizedBox(height: 4),
                Text(
                  "${_summary?.totalScore ?? 0}",
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF574400)),
                ),
                Text(
                  "Kumpulkan bintang dengan rajin belajar!",
                  style: TextStyle(fontSize: 12, color: const Color(0xFF574400).withValues(alpha: 0.7)),
                ),
              ],
            ),
          ),
          const Icon(Icons.volume_up, color: Color(0xFF574400), size: 24),
        ],
      ),
    );
  }

  Widget _buildTopikCard() {
    final topikProgress = (_bodyCount / 5).clamp(0.0, 1.0);
    final pct = (topikProgress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Tubuhku Rahasiaku",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF0B57D0).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.accessibility_new, color: Color(0xFF0B57D0), size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "$pct%",
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF0B57D0)),
          ),
          const SizedBox(height: 8),
          // Segmented progress bar
          Row(
            children: List.generate(5, (i) {
              final filled = i < (pct / 20).round();
              return Expanded(
                child: Container(
                  height: 12,
                  margin: EdgeInsets.only(right: i < 4 ? 4 : 0),
                  decoration: BoxDecoration(
                    color: filled ? const Color(0xFF0B57D0) : Colors.grey[300],
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.green[100],
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.play_arrow, color: Colors.green, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Video Animasi",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Text(
                  "$_videoCount dari 5 video ditonton",
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(5, (i) {
                    final watched = i < _videoCount;
                    return Container(
                      width: 28,
                      height: 28,
                      margin: EdgeInsets.only(right: i < 4 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: watched ? Colors.green[700] : Colors.grey[200],
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          "${i + 1}",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: watched ? Colors.white : Colors.grey[500],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(GameProvider gameProvider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.psychology, color: Colors.red, size: 28),
              ),
              const SizedBox(width: 14),
              const Text(
                "Game Edukatif",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _gameSubItem("Puzzle Bentuk", _bestPuzzle, gameProvider),
          const SizedBox(height: 12),
          _gameSubItem("Mencocokkan", _bestMenjodohkan, gameProvider),
          const SizedBox(height: 12),
          _gameSubItem("Mewarnai", _bestMewarnai, gameProvider),
        ],
      ),
    );
  }

  Widget _gameSubItem(String name, int bestScore, GameProvider gameProvider) {
    return Row(
      children: [
        const Icon(Icons.volume_up, size: 18, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ),
        _starRow(_scoreToStars(bestScore)),
      ],
    );
  }

  Widget _buildMainLagiButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0B57D0),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 2,
        ),
        onPressed: () => Navigator.pushNamed(context, '/Game'),
        icon: const Text(
          "MAIN LAGI",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        label: const Icon(Icons.arrow_forward, size: 20),
      ),
    );
  }

  void _showExportDialog() {
    final passwordCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Export Nilai Semua Siswa"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Masukkan password guru untuk export Excel:"),
            const SizedBox(height: 12),
            TextField(
              controller: passwordCtrl,
              obscureText: true,
              decoration: InputDecoration(
                hintText: "Password",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            const Text("Data semua siswa (ID, Nama, Nilai per Game, Tanggal)",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              final provider = context.read<ProgressProvider>();
              if (provider.verifyParentPassword(passwordCtrl.text)) {
                Navigator.pop(ctx);
                _exportExcel();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Password salah!"), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text("Export"),
          ),
        ],
      ),
    );
  }
}

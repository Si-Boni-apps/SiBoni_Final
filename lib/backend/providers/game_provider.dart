import 'package:flutter/foundation.dart';
import '../services/database_service.dart';

class GameProvider extends ChangeNotifier {
  static const Map<String, int> _parTimes = {
    'menjodohkan': 30,
    'puzzle': 60,
    'mewarnai': 45,
    'body_animasi': 0,
  };

  static const Map<String, int> _maxTimes = {
    'menjodohkan': 120,
    'puzzle': 180,
    'mewarnai': 150,
    'body_animasi': 0,
  };

  static const int _baseScore = 70;
  static const int _maxBonus = 30;
  static const int _minScore = 10;

  int calculateScore(String gameType, int durationSeconds) {
    if (gameType == 'body_animasi') return 100;

    final par = _parTimes[gameType] ?? 30;
    final maxTime = _maxTimes[gameType] ?? 120;

    if (durationSeconds <= par) return 100;

    final excess = durationSeconds - par;
    final maxExcess = maxTime - par;
    final ratio = (excess / maxExcess).clamp(0.0, 1.0);
    final bonus = (_maxBonus * (1 - ratio)).round();
    return (_baseScore + bonus).clamp(_minScore, 100);
  }

  String gameTypeLabel(String gameType) {
    switch (gameType) {
      case 'menjodohkan':
        return 'Menjodohkan';
      case 'puzzle':
        return 'Susun Puzzle';
      case 'mewarnai':
        return 'Mewarnai';
      case 'body_animasi':
        return 'Animasi Tubuh';
      default:
        return gameType;
    }
  }

  Future<void> saveGameResult({
    required String userId,
    required String gameType,
    required int durationSeconds,
  }) async {
    final db = await DatabaseService().database;
    final score = calculateScore(gameType, durationSeconds);
    final now = DateTime.now().toIso8601String();

    await db.insert('game_sessions', {
      'user_id': userId,
      'game_type': gameType,
      'score': score,
      'duration_seconds': durationSeconds,
      'completed_at': now,
    });

    notifyListeners();
  }
}

class ProgressSummary {
  final String userId;
  final int totalGamesPlayed;
  final double averageScore;
  final int bestScore;
  final int totalScore;
  final int totalDurationSeconds;

  ProgressSummary({
    required this.userId,
    required this.totalGamesPlayed,
    required this.averageScore,
    required this.bestScore,
    required this.totalScore,
    required this.totalDurationSeconds,
  });
}

class GameResult {
  final int id;
  final String gameType;
  final int score;
  final int durationSeconds;
  final String completedAt;

  GameResult({
    required this.id,
    required this.gameType,
    required this.score,
    required this.durationSeconds,
    required this.completedAt,
  });

  factory GameResult.fromMap(Map<String, dynamic> map) => GameResult(
        id: map['id'] as int,
        gameType: map['game_type'] as String,
        score: map['score'] as int,
        durationSeconds: map['duration_seconds'] as int,
        completedAt: map['completed_at'] as String,
      );
}

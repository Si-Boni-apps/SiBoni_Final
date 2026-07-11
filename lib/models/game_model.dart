class GameSession {
  final int? id;
  final String userId;
  final String gameType;
  final int score;
  final int durationSeconds;
  final String completedAt;

  GameSession({
    this.id,
    required this.userId,
    required this.gameType,
    required this.score,
    required this.durationSeconds,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'game_type': gameType,
        'score': score,
        'duration_seconds': durationSeconds,
        'completed_at': completedAt,
      };

  factory GameSession.fromMap(Map<String, dynamic> map) => GameSession(
        id: map['id'] as int?,
        userId: map['user_id'] as String,
        gameType: map['game_type'] as String,
        score: map['score'] as int,
        durationSeconds: map['duration_seconds'] as int,
        completedAt: map['completed_at'] as String,
      );
}

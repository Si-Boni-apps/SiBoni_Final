import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:excel/excel.dart';
import '../models/progress_model.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';

class ProgressProvider extends ChangeNotifier {
  static const String parentPassword = 'siboni';
  bool _parentAccess = false;

  bool get parentAccess => _parentAccess;

  bool verifyParentPassword(String password) {
    _parentAccess = password.toLowerCase() == parentPassword;
    notifyListeners();
    return _parentAccess;
  }

  void lockParentAccess() {
    _parentAccess = false;
    notifyListeners();
  }

  Future<List<GameResult>> getUserSessions(String userId) async {
    final db = await DatabaseService().database;
    final results = await db.query(
      'game_sessions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'completed_at DESC',
      limit: 50,
    );
    return results.map((e) => GameResult.fromMap(e)).toList();
  }

  Future<List<GameResult>> getAllSessions() async {
    final db = await DatabaseService().database;
    final results = await db.query(
      'game_sessions',
      orderBy: 'completed_at DESC',
    );
    return results.map((e) => GameResult.fromMap(e)).toList();
  }

  Future<ProgressSummary?> getUserSummary(String userId) async {
    final db = await DatabaseService().database;
    final results = await db.query(
      'game_sessions',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    if (results.isEmpty) return null;

    final totalGames = results.length;
    final totalScore = results.fold<int>(0, (sum, r) => sum + (r['score'] as int));
    final avgScore = totalScore / totalGames;
    final bestScore = results.fold<int>(0, (best, r) {
      final s = r['score'] as int;
      return s > best ? s : best;
    });
    final totalDuration = results.fold<int>(0, (sum, r) => sum + (r['duration_seconds'] as int));

    return ProgressSummary(
      userId: userId,
      totalGamesPlayed: totalGames,
      averageScore: avgScore,
      bestScore: bestScore,
      totalScore: totalScore,
      totalDurationSeconds: totalDuration,
    );
  }

  Future<String> exportAllToExcel() async {
    final db = await DatabaseService().database;
    final users = await db.query('users', orderBy: 'created_at ASC');

    final excel = Excel.createExcel();
    final sheet = excel['Rekap Nilai'];

    sheet.appendRow([
      TextCellValue('No'),
      TextCellValue('ID Siswa'),
      TextCellValue('Nama'),
      TextCellValue('Jenis Game'),
      TextCellValue('Nilai'),
      TextCellValue('Durasi (detik)'),
      TextCellValue('Tanggal'),
    ]);

    int no = 1;
    for (final user in users) {
      final sessions = await db.query(
        'game_sessions',
        where: 'user_id = ?',
        whereArgs: [user['id']],
        orderBy: 'completed_at ASC',
      );

      if (sessions.isEmpty) {
        sheet.appendRow([
          TextCellValue(no.toString()),
          TextCellValue(user['id'] as String),
          TextCellValue(user['name'] as String),
          TextCellValue('-'),
          TextCellValue('0'),
          TextCellValue('0'),
          TextCellValue('-'),
        ]);
        no++;
      } else {
        for (final session in sessions) {
          String gameLabel;
          switch (session['game_type'] as String) {
            case 'menjodohkan':
              gameLabel = 'Menjodohkan';
              break;
            case 'puzzle':
              gameLabel = 'Susun Puzzle';
              break;
            case 'mewarnai':
              gameLabel = 'Mewarnai';
              break;
            case 'body_animasi':
              gameLabel = 'Animasi Tubuh';
              break;
            default:
              gameLabel = session['game_type'] as String;
          }
          sheet.appendRow([
            TextCellValue(no.toString()),
            TextCellValue(user['id'] as String),
            TextCellValue(user['name'] as String),
            TextCellValue(gameLabel),
            TextCellValue(session['score'].toString()),
            TextCellValue(session['duration_seconds'].toString()),
            TextCellValue((session['completed_at'] as String).substring(0, 10)),
          ]);
          no++;
        }
      }
    }

    final exportDir = await StorageService.getExportDir();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = '$exportDir/rekap_nilai_$timestamp.xlsx';
    final fileBytes = excel.save();
    if (fileBytes != null) {
      await File(filePath).writeAsBytes(fileBytes);
    }
    return filePath;
  }
}

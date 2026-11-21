import 'package:shared_preferences/shared_preferences.dart';

class ScoreRecords {
  const ScoreRecords({
    required this.highScore,
    required this.bestWave,
  });

  final int highScore;
  final int bestWave;
}

class ScoreRepository {
  static const _highScoreKey = 'space_arcade_high_score';
  static const _bestWaveKey = 'space_arcade_best_wave';

  Future<ScoreRecords> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    return ScoreRecords(
      highScore: prefs.getInt(_highScoreKey) ?? 0,
      bestWave: prefs.getInt(_bestWaveKey) ?? 1,
    );
  }

  Future<ScoreRecords> saveRun({
    required int score,
    required int wave,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final prevHigh = prefs.getInt(_highScoreKey) ?? 0;
    final prevWave = prefs.getInt(_bestWaveKey) ?? 1;

    final nextHigh = score > prevHigh ? score : prevHigh;
    final nextWave = wave > prevWave ? wave : prevWave;

    if (nextHigh != prevHigh) {
      await prefs.setInt(_highScoreKey, nextHigh);
    }
    if (nextWave != prevWave) {
      await prefs.setInt(_bestWaveKey, nextWave);
    }

    return ScoreRecords(highScore: nextHigh, bestWave: nextWave);
  }
}

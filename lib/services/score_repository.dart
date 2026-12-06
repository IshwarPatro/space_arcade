import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_state.dart';

class ScoreRecords {
  const ScoreRecords({
    required this.highScore,
    required this.bestWave,
    this.selectedSkin = ShipSkin.vanguard,
    this.selectedTerrain = SpaceTerrain.deepNebula,
  });

  final int highScore;
  final int bestWave;
  final ShipSkin selectedSkin;
  final SpaceTerrain selectedTerrain;
}

class ScoreRepository {
  static const _highScoreKey = 'space_arcade_high_score';
  static const _bestWaveKey = 'space_arcade_best_wave';
  static const _skinKey = 'space_arcade_ship_skin';
  static const _terrainKey = 'space_arcade_terrain';

  Future<ScoreRecords> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final skinIdx = (prefs.getInt(_skinKey) ?? 0)
        .clamp(0, ShipSkin.values.length - 1);
    final terrainIdx = (prefs.getInt(_terrainKey) ?? 0)
        .clamp(0, SpaceTerrain.values.length - 1);

    return ScoreRecords(
      highScore: prefs.getInt(_highScoreKey) ?? 0,
      bestWave: prefs.getInt(_bestWaveKey) ?? 1,
      selectedSkin: ShipSkin.values[skinIdx],
      selectedTerrain: SpaceTerrain.values[terrainIdx],
    );
  }

  Future<void> savePreferences({
    ShipSkin? skin,
    SpaceTerrain? terrain,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (skin != null) {
      await prefs.setInt(_skinKey, skin.index);
    }
    if (terrain != null) {
      await prefs.setInt(_terrainKey, terrain.index);
    }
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

    final skinIdx = (prefs.getInt(_skinKey) ?? 0)
        .clamp(0, ShipSkin.values.length - 1);
    final terrainIdx = (prefs.getInt(_terrainKey) ?? 0)
        .clamp(0, SpaceTerrain.values.length - 1);

    return ScoreRecords(
      highScore: nextHigh,
      bestWave: nextWave,
      selectedSkin: ShipSkin.values[skinIdx],
      selectedTerrain: SpaceTerrain.values[terrainIdx],
    );
  }
}

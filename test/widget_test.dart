import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spacecraftarcade/main.dart';
import 'package:spacecraftarcade/models/game_state.dart';
import 'package:spacecraftarcade/services/boss_manifest.dart';
import 'package:spacecraftarcade/services/score_repository.dart';

void main() {
  group('ScoreRepository', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('returns default records when empty', () async {
      final repo = ScoreRepository();
      final records = await repo.loadRecords();
      expect(records.highScore, 0);
      expect(records.bestWave, 1);
    });

    test('persists only higher scores and waves', () async {
      final repo = ScoreRepository();

      final first = await repo.saveRun(score: 1200, wave: 3);
      expect(first.highScore, 1200);
      expect(first.bestWave, 3);

      final lower = await repo.saveRun(score: 500, wave: 2);
      expect(lower.highScore, 1200);
      expect(lower.bestWave, 3);

      final higher = await repo.saveRun(score: 2500, wave: 5);
      expect(higher.highScore, 2500);
      expect(higher.bestWave, 5);
    });
  });

  group('HudSnapshot', () {
    test('copyWith clears boss and wave banner when requested', () {
      const initial = HudSnapshot(
        score: 400,
        bossHealthFraction: 0.75,
        bossName: 'DREADNOUGHT MK-1',
        waveBannerText: 'BOSS WAVE 3',
      );

      final cleared = initial.copyWith(clearBoss: true, clearWaveBanner: true);
      expect(cleared.score, 400);
      expect(cleared.bossHealthFraction, isNull);
      expect(cleared.bossName, isNull);
      expect(cleared.waveBannerText, isNull);
    });
  });

  group('BossManifest', () {
    test('parses custom bosses and cycles by boss wave', () {
      const raw = '''
      {
        "bosses": [
          {
            "id": "babu_rao",
            "name": "BABU RAO",
            "sheet": "bosses/babu_rao_sheet.png",
            "frames": 8,
            "frameWidth": 96,
            "frameHeight": 96,
            "stepTime": 0.125
          },
          {
            "id": "jethalal",
            "name": "JETHALAL",
            "sheet": "bosses/jethalal_sheet.png",
            "frames": 10,
            "frameWidth": 96,
            "frameHeight": 96,
            "stepTime": 0.1
          }
        ]
      }
      ''';

      final manifest = BossManifest.fromJsonString(raw);
      expect(manifest.hasCustomBosses, isTrue);
      expect(manifest.bossForWave(3)?.name, 'BABU RAO');
      expect(manifest.bossForWave(6)?.name, 'JETHALAL');
      expect(manifest.bossForWave(9)?.name, 'BABU RAO');
    });
  });

  group('SpaceArcadeApp widget', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('shows retro splash screen and transitions to start menu', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const SpaceArcadeApp());
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('SPACE'), findsOneWidget);
      expect(find.text('ARCADE'), findsOneWidget);
      expect(find.text('BOOTING SYSTEMS...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2000));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('LAUNCH'), findsOneWidget);
    });

    testWidgets('shows start menu and transitions to HUD on Launch', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const SpaceArcadeApp(showSplash: false));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('SPACE'), findsOneWidget);
      expect(find.text('ARCADE'), findsOneWidget);
      expect(find.text('LAUNCH'), findsOneWidget);

      await tester.tap(find.text('LAUNCH'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('WAVE 1'), findsWidgets);
      expect(find.byTooltip('Pause'), findsOneWidget);
    });
  });
}

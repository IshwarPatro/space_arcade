import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game/space_arcade_game.dart';
import 'overlays/game_over_overlay.dart';
import 'overlays/hud_overlay.dart';
import 'overlays/pause_overlay.dart';
import 'overlays/start_menu_overlay.dart';
import 'screens/splash_screen.dart';
import 'widgets/arcade_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(const SpaceArcadeApp());
}

class SpaceArcadeApp extends StatelessWidget {
  const SpaceArcadeApp({super.key, this.showSplash = true});

  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Space Arcade',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: ArcadeColors.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ArcadeColors.cyan,
          brightness: Brightness.dark,
        ),
      ),
      home: showSplash ? const SplashScreen() : const SpaceArcadeScreen(),
    );
  }
}

class SpaceArcadeScreen extends StatefulWidget {
  const SpaceArcadeScreen({super.key});

  @override
  State<SpaceArcadeScreen> createState() => _SpaceArcadeScreenState();
}

class _SpaceArcadeScreenState extends State<SpaceArcadeScreen> {
  late final SpaceArcadeGame _game;

  @override
  void initState() {
    super.initState();
    _game = SpaceArcadeGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameWidget<SpaceArcadeGame>(
            game: _game,
            initialActiveOverlays: const [StartMenuOverlay.id],
            overlayBuilderMap: {
              StartMenuOverlay.id: (context, game) =>
                  StartMenuOverlay(game: game),
              HudOverlay.id: (context, game) => HudOverlay(game: game),
              PauseOverlay.id: (context, game) => PauseOverlay(game: game),
              GameOverOverlay.id: (context, game) =>
                  GameOverOverlay(game: game),
            },
          ),
          const CrtScanlinesOverlay(),
        ],
      ),
    );
  }
}

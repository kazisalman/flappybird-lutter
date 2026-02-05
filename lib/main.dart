import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'game/flappy_game.dart';
import 'ui/game_over_overlay.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flappy Bird 2026',
      debugShowCheckedModeBanner: false,
      home: const GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final FlappyGame _game;

  @override
  void initState() {
    super.initState();
    _game = FlappyGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget(
        game: _game,
        overlayBuilderMap: {
          'GameOver': (context, FlappyGame game) => GameOverOverlay(game: game),
        },
      ),
    );
  }
}

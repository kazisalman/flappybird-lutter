import 'dart:math';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/parallax.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bird.dart';
import 'ground.dart';
import 'pipe.dart';
import 'game_state.dart';

class FlappyGame extends FlameGame with TapCallbacks, HasCollisionDetection {
  late Bird bird;
  late Ground ground;
  late TextComponent scoreText;
  late TextComponent highScoreComponent;
  
  int score = 0;
  int highScore = 0;
  GameState gameState = GameState.welcome;
  double pipeSpawnTimer = 0;
  final Random random = Random();
  late SharedPreferences prefs;

  @override
  Future<void> onLoad() async {
    super.onLoad();

    // Background Parallax
    final parallax = await loadParallaxComponent(
      [
        ParallaxImageData('background.png'),
      ],
      baseVelocity: Vector2(20, 0),
      velocityMultiplierDelta: Vector2(1.5, 1.0),
    );
    add(parallax);

    bird = Bird();
    ground = Ground();
    
    scoreText = TextComponent(
      text: '0',
      position: Vector2(size.x / 2, 80),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 60,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );

    highScoreComponent = TextComponent(
      text: 'HI: 0',
      position: Vector2(size.x - 20, 40),
      anchor: Anchor.topRight,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );

    add(bird);
    add(ground);
    add(scoreText);
    add(highScoreComponent);

    bird.reset();

    await _initPrefs();
    
    // Show welcome overlay initially
    overlays.add('Welcome');
    pauseEngine(); // Game starts paused in Welcome state
  }

  Future<void> _initPrefs() async {
    prefs = await SharedPreferences.getInstance();
    highScore = prefs.getInt('highScore') ?? 0;
    highScoreComponent.text = 'HI: $highScore';
  }

  void resetGame() {
    score = 0;
    scoreText.text = '0';
    gameState = GameState.playing;
    bird.reset();
    pipeSpawnTimer = 0;
    
    // Remove existing pipes
    children.whereType<PipePair>().forEach((pipe) => pipe.removeFromParent());
    
    overlays.remove('GameOver');
    resumeEngine();
  }

  void startGame() {
    gameState = GameState.playing;
    resumeEngine();
  }

  void gameOver() {
    gameState = GameState.gameOver;
    pauseEngine();
    
    if (score > highScore) {
      highScore = score;
      highScoreComponent.text = 'HI: $highScore';
      prefs.setInt('highScore', highScore);
    }
    
    overlays.add('GameOver');
  }

  void incrementScore() {
    score++;
    scoreText.text = score.toString();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (gameState == GameState.playing) {
      pipeSpawnTimer += dt;
      if (pipeSpawnTimer >= 2.0) {
        spawnPipe();
        pipeSpawnTimer = 0;
      }

      // Check for collisions with ground or screen boundaries
      if (bird.position.y > size.y - 120 || bird.position.y < 0) {
        gameOver();
      }
    } else if (gameState == GameState.welcome) {
      bird.velocity = 0;
      bird.position = Vector2(100, size.y / 2);
    }
  }

  void spawnPipe() {
    double minCenter = 200;
    double maxCenter = size.y - 300;
    double centerY = minCenter + random.nextDouble() * (maxCenter - minCenter);
    add(PipePair(centerY: centerY));
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (gameState == GameState.playing) {
      bird.flap();
    }
    // We handle Welcome start via Flutter button overlay to ensure zero latency overlap
  }
}

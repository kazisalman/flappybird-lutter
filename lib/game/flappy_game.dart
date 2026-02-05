import 'dart:math';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'bird.dart';
import 'ground.dart';
import 'pipe.dart';
import 'game_state.dart';

class FlappyGame extends FlameGame with TapCallbacks, HasCollisionDetection {
  late Bird bird;
  late Ground ground;
  late TextComponent scoreText;
  
  int score = 0;
  GameState gameState = GameState.ready;
  double pipeSpawnTimer = 0;
  final Random random = Random();

  @override
  Future<void> onLoad() async {
    super.onLoad();

    // Background
    add(RectangleComponent(
      size: size,
      paint: Paint()..color = Colors.lightBlue,
    ));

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

    add(bird);
    add(ground);
    add(scoreText);

    resetGame();
  }

  void resetGame() {
    score = 0;
    scoreText.text = '0';
    gameState = GameState.ready;
    bird.reset();
    pipeSpawnTimer = 0;
    
    // Remove existing pipes
    children.whereType<PipePair>().forEach((pipe) => pipe.removeFromParent());
    
    overlays.remove('GameOver');
    resumeEngine();
  }

  void startGame() {
    gameState = GameState.playing;
  }

  void gameOver() {
    gameState = GameState.gameOver;
    pauseEngine();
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
    } else if (gameState == GameState.ready) {
      // Keep bird hovering or static
      bird.velocity = 0;
      bird.position = size / 2;
    }
  }

  void spawnPipe() {
    // Ground is at y = size.y - 100
    // We want the gap to be between 150 and size.y - 250
    double minCenter = 200;
    double maxCenter = size.y - 300;
    double centerY = minCenter + random.nextDouble() * (maxCenter - minCenter);
    add(PipePair(centerY: centerY));
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (gameState == GameState.ready) {
      startGame();
      bird.flap();
    } else if (gameState == GameState.playing) {
      bird.flap();
    }
  }
}

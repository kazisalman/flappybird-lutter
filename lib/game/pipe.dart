import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'flappy_game.dart';

class Pipe extends RectangleComponent with HasGameRef<FlappyGame> {
  Pipe({required bool isTop, required double height})
      : super(
          size: Vector2(60, height),
          paint: Paint()..color = Colors.green,
          anchor: isTop ? Anchor.topCenter : Anchor.bottomCenter,
        );

  @override
  Future<void> onLoad() async {
    super.onLoad();
    add(RectangleHitbox());
  }
}

class PipePair extends PositionComponent with HasGameRef<FlappyGame> {
  static const double speed = 200;
  static const double gapSize = 160;
  bool scored = false;

  PipePair({required double centerY}) {
    position.y = 0;
    this.centerY = centerY;
  }

  late double centerY;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    
    position.x = gameRef.size.x + 30; // Start off screen

    final topHeight = centerY - (gapSize / 2);
    final bottomHeight = gameRef.size.y - centerY - (gapSize / 2) - 100; // 100 is ground height

    add(Pipe(isTop: true, height: topHeight)..position = Vector2(0, 0));
    add(Pipe(isTop: false, height: bottomHeight)..position = Vector2(0, gameRef.size.y - 100));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= speed * dt;

    if (position.x < -60) {
      removeFromParent();
    }

    if (!scored && position.x < gameRef.bird.position.x) {
      scored = true;
      gameRef.incrementScore();
    }
  }
}

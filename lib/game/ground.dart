import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'flappy_game.dart';

class Ground extends RectangleComponent with HasGameRef<FlappyGame> {
  Ground()
      : super(
          paint: Paint()..color = Colors.brown,
          anchor: Anchor.bottomCenter,
        );

  @override
  Future<void> onLoad() async {
    super.onLoad();
    size = Vector2(gameRef.size.x, 100);
    position = Vector2(gameRef.size.x / 2, gameRef.size.y);
    add(RectangleHitbox());
  }
}

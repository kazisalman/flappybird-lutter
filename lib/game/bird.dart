import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'flappy_game.dart';
import 'pipe.dart';
import 'ground.dart';

class Bird extends CircleComponent with HasGameRef<FlappyGame>, CollisionCallbacks {
  Bird()
      : super(
          radius: 20,
          anchor: Anchor.center,
          paint: Paint()..color = Colors.yellow,
        );

  static const double gravity = 1000;
  static const double jumpVelocity = -300;
  double velocity = 0;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    add(CircleHitbox());
  }

  void flap() {
    velocity = jumpVelocity;
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Apply gravity
    velocity += gravity * dt;
    position.y += velocity * dt;

    // Angle bird based on velocity
    angle = (velocity / 1000).clamp(-0.5, 0.5);
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Pipe || other is Ground) {
      gameRef.gameOver();
    }
  }

  void reset() {
    position = gameRef.size / 2;
    velocity = 0;
    angle = 0;
  }
}

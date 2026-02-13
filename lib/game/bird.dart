import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'flappy_game.dart';
import 'pipe.dart';
import 'ground.dart';
import 'game_state.dart';

class Bird extends SpriteComponent with HasGameRef<FlappyGame>, CollisionCallbacks {
  Bird()
      : super(
          size: Vector2(60, 60),
          anchor: Anchor.center,
        );

  static const double gravity = 1000;
  static const double jumpVelocity = -300;
  double velocity = 0;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    
    // Load image and manually remove the magenta background
    final ui.Image rawImage = await gameRef.images.load('bird.png');
    final ui.Image transparentImage = await _makeTransparent(rawImage);
    sprite = Sprite(transparentImage);
    
    add(CircleHitbox(radius: 20, anchor: Anchor.center, position: size / 2));
  }

  Future<ui.Image> _makeTransparent(ui.Image image) async {
    final pixels = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (pixels == null) return image;

    final List<int> list = pixels.buffer.asUint8List();
    for (int i = 0; i < list.length; i += 4) {
      int r = list[i];
      int g = list[i + 1];
      int b = list[i + 2];
      
      // Check for magenta (255, 0, 255) or similar shades
      if (r > 200 && g < 50 && b > 200) {
        list[i + 3] = 0; // Set alpha to 0 (fully transparent)
      }
    }

    final Completer<ui.Image> completer = Completer();
    ui.decodeImageFromPixels(
      Uint8List.fromList(list),
      image.width,
      image.height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }

  void flap() {
    velocity = jumpVelocity;
  }

  @override
  void update(double dt) {
    if (gameRef.gameState != GameState.playing) return;
    
    super.update(dt);
    velocity += gravity * dt;
    position.y += velocity * dt;
    angle = (velocity / 1000).clamp(-0.5, 0.5);
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Pipe || other is Ground) {
      gameRef.gameOver();
    }
  }

  void reset() {
    position = Vector2(100, gameRef.size.y / 2);
    velocity = 0;
    angle = 0;
  }
}

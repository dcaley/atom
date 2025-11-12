import 'dart:math';

import 'package:atom/particle.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

// The sprite representation of a nucleus.
class NucleusSprite extends SpriteAnimationComponent with CollisionCallbacks, HasGameReference{

  static final int velocity = 5;

  NucleusSprite({required super.position, required super.animation, required super.angle}) : super(anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: width/2-Particle.particleRadius/2));
  }

  @override
  void update(double dt) {
    super.update(dt);

    final dx = velocity*cos(angle);
    final dy = velocity*sin(angle);

    // move the component, not letting it "escape" the screen
    position.x += dx;
    position.y += dy;
    position.clamp(
      Vector2(-game.size.x/2+width/2, -game.size.y/2+height/2),
      Vector2(game.size.x/2-width/2, game.size.y/2-height/2),
    );

    // bounce off the "walls" of the screen
    if(position.x.abs()>=game.size.x/2-width/2){
      angle = atan2(dy, -1*dx);
    }
    if(position.y.abs()>=game.size.y/2-height/2){
      angle = atan2(-1*dy, dx);
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    // bounce off at the appropriate angle
    final collisionNormal = (absoluteCenter - other.absoluteCenter).normalized();
    angle = atan2(collisionNormal.y, collisionNormal.x);
  }
}
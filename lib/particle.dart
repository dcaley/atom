import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Particle extends CircleComponent{

  final Vector3 position3;
  final Color color;
  static final particleRadius = 15.0;

  Particle(this.position3, this.color) : super(radius: particleRadius, anchor: Anchor.center) {

    position.x = position3.x;
    position.y = position3.y;

    paint = Paint()..color = color;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    canvas.drawCircle(Offset(radius, radius), radius, Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
    );

    canvas.drawCircle(
      Offset(radius/1.5, radius/1.5),
      3,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
  }
}
import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'particle.dart';

// The 3D representation of a nucleus.
class Nucleus extends PositionComponent with Snapshot{

  final particles = <Particle>[];

  Nucleus();

  @override
  Future<void> onLoad() async {

    final particleCount = 100;
    final tries = 100;
    final r = Random();

    // add the center particle
    particles.add(Particle(Vector3(0, 0, 0), Colors.red));

    for(int i=0; i<particleCount-1; i++){

      double closest = double.infinity;
      final closestVector = Vector3.zero();

      // "drop" particles at random rotations, use the one closest to the center
      for(int j=0; j<tries; j++) {
        double distance = Particle.particleRadius * 2;
        final position = Vector3(distance, 0, 0);
        final rotation = Vector3(r.nextDouble() * pi * 2, r.nextDouble() * pi * 2, r.nextDouble() * pi * 2);

        while (intersects(position)) {
          distance++;
          position.setValues(distance, 0, 0);
          Matrix3.rotationX(rotation.x).transform(position);
          Matrix3.rotationY(rotation.y).transform(position);
          Matrix3.rotationZ(rotation.z).transform(position);
        }

        if (distance < closest) {
          closest = distance;
          closestVector.setFrom(position);
        }
      }

      width = max(closest*2, width);
      particles.add(Particle(closestVector, i%2==0 ? Colors.blue : Colors.red));
    }

    addAll(particles);

    width += Particle.particleRadius*2;
    height = width;
  }

  @override
  bool get renderSnapshot => false;

  // test if a nucleus intersects with any other
  bool intersects(Vector3 position){
    for(Particle b in particles){
      // let them overlap just a little
      if(position.distanceTo(b.position3)<Particle.particleRadius*1.9){
        return true;
      }
    }

    return false;
  }

  void rotate(Vector3 rotation){
    for (Particle b in particles) {
      Matrix3.rotationX(rotation.x).transform(b.position3);
      Matrix3.rotationY(rotation.y).transform(b.position3);
      Matrix3.rotationZ(rotation.z).transform(b.position3);

      b.position.x = b.position3.x;
      b.position.y = b.position3.y;
    }

    // after rotating, sort by depth
    particles.sort((a, b) => a.position3.z.compareTo(b.position3.z));
    for (int i = 0; i < particles.length; i++) {
      particles[i].priority = i;
    }
  }
}
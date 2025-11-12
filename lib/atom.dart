import 'dart:math';

import 'package:atom/particle.dart';
import 'package:atom/nucleus_sprite.dart';
import 'package:flame/components.dart';
import 'package:flame/extensions.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'nucleus.dart';

class Atom extends FlameGame with HasCollisionDetection, HasGameReference{

  final sprites = <NucleusSprite>[];
  final n = Nucleus();

  @override
  Future<void> onLoad() async {

    world.add(n);

    // rotate the nucleus, taking snapshots at each interval, stitch those together to make a sprite
    final frames = <SpriteAnimationFrame>[];
    for(int i=0; i<100; i++){
      n.rotate(Vector3(0, (2*pi)/100, 0));
      // z values may have changed, be sure to recalculate
      n.rebalanceChildren();

      for(Particle b in n.particles){
        b.position.x += n.width/2;
        b.position.y += n.width/2;
      }

      frames.add(SpriteAnimationFrame(Sprite(await n.takeSnapshot().toImage((n.width).round(), (n.width).round())), 0.02));
    }

    // don't need this any more
    world.remove(n);

    final r = Random();
    int attempts = 0;
    for(int i=0; i<10;){

      final position = Vector2(
        r.nextInt((size.x-n.width*2).toInt())-(size.x-n.width)/2,
        r.nextInt((size.y-n.height*2).toInt())-(size.y-n.height)/2,
      );

      bool collides = false;
      for(NucleusSprite n in sprites){
        if(position.distanceTo(n.position)<n.width){
          collides = true;
          break;
        }
      }

      if(!collides){
        // find a place to add a nucleus without it colliding with another
        sprites.add(NucleusSprite(position: position, angle: (r.nextDouble()*2*pi).toNormalizedAngle(), animation: SpriteAnimation(frames)));
        i++;
      }
      else{
        // give up if there is no place to add another nucleus
        if(attempts++ > 100){
          break;
        }
      }
    }


    world.addAll(sprites);
  }

  @override
  Color backgroundColor() => Colors.yellow.shade100;
}
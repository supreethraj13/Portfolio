import 'package:flutter/animation.dart';

abstract final class MotionTokens {
  static const spring = Cubic(.2, .8, .3, 1.13);
  static const text = Duration(milliseconds: 700);
  static const letterGap = Duration(milliseconds: 35);
  static const wordGap = Duration(milliseconds: 60);
  static const lineGap = Duration(milliseconds: 120);
  static const tint = Duration(milliseconds: 600);
  static const hover = Duration(milliseconds: 300);
  static const route = Duration(milliseconds: 450);
  static const theme = Duration(milliseconds: 300);
  static const phoneLead = Duration(milliseconds: 300);
  static const phonePress = Duration(milliseconds: 120);
  static const phoneRise = Duration(milliseconds: 800);
  static const phoneGap = Duration(milliseconds: 150);
  static const screenWake = Duration(milliseconds: 400);
  static const glare = Duration(milliseconds: 900);
  static const idle = Duration(seconds: 6);
  static const magneticDistance = 8.0;
  static const phoneRiseDistance = 40.0;
  static const phoneFloat = 4.0;
}

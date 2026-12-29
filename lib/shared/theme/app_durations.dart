import 'package:flutter/animation.dart';

abstract class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);

  static const Curve curveFast = Curves.easeOutCubic;
  static const Curve curveMedium = Curves.easeInOutCubic;
  static const Curve curveBounce = Curves.elasticOut;
}

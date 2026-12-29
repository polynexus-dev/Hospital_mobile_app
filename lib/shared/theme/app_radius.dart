import 'package:flutter/material.dart';

abstract class AppRadius {
  static const double input = 14.0;
  static const double button = 14.0;
  static const double card = 24.0;
  static const double cardSmall = 16.0;
  static const double chip = 100.0;
  static const double badge = 100.0;

  static const BorderRadius borderRadiusInput = BorderRadius.all(Radius.circular(input));
  static const BorderRadius borderRadiusButton = BorderRadius.all(Radius.circular(button));
  static const BorderRadius borderRadiusCard = BorderRadius.all(Radius.circular(card));
  static const BorderRadius borderRadiusCardSmall = BorderRadius.all(Radius.circular(cardSmall));
  static const BorderRadius borderRadiusPill = BorderRadius.all(Radius.circular(chip));
}

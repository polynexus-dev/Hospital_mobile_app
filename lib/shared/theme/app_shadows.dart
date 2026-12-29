import 'package:flutter/material.dart';

abstract class AppShadows {
  static const List<BoxShadow> softCard = [
    BoxShadow(
      color: Color(0x0C1E3A8A),
      blurRadius: 24,
      spreadRadius: 0,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x050F172A),
      blurRadius: 6,
      spreadRadius: 0,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> buttonPrimary = [
    BoxShadow(
      color: Color(0x281E3A8A),
      blurRadius: 16,
      spreadRadius: 0,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> inputActive = [
    BoxShadow(
      color: Color(0x1A2563EB),
      blurRadius: 8,
      spreadRadius: 0,
      offset: Offset(0, 2),
    ),
  ];
}

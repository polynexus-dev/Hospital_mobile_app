import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract class AppTypography {
  static TextStyle get font => GoogleFonts.inter();

  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  static const double fontSizeH1 = 28.0;
  static const double fontSizeH2 = 24.0;
  static const double fontSizeH3 = 20.0;
  static const double fontSizeTitle = 18.0;
  static const double fontSizeSubtitle = 16.0;
  static const double fontSizeBody = 14.0;
  static const double fontSizeBodySmall = 12.0;
  static const double fontSizeLabelTiny = 11.0;
  static const double fontSizeCaption = 10.0;
}

import 'package:flutter/material.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';

class AppStyles {
  // ── Tamaños de fuente ──────────────────────────────────────
  static const double fontXs   = 12;
  static const double fontSm   = 13;
  static const double fontMd   = 14;
  static const double fontLg   = 15;
  static const double fontXl   = 22;

  // ── Estilos de texto ──────────────────────────────────────
  static const TextStyle appName = TextStyle(
    color: appPrimary, fontSize: fontXs,
    letterSpacing: 2, fontWeight: FontWeight.w500,
  );

  static const TextStyle screenTitle = TextStyle(
    color: Colors.white, fontSize: fontXl,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle screenSubtitle = TextStyle(
    color: appTextMuted, fontSize: fontMd,
  );

  static const TextStyle label = TextStyle(
    color: appTextMuted, fontSize: fontXs,
  );

  static const TextStyle link = TextStyle(
    color: appPrimary, fontSize: fontSm,
  );

  static const TextStyle mutedText = TextStyle(
    color: appTextDim, fontSize: fontSm,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: fontLg, fontWeight: FontWeight.w500,
  );

  static const TextStyle fieldText = TextStyle(
    color: Colors.white, fontSize: fontMd,
  );

  static const TextStyle hintText = TextStyle(
    color: appTextLight,
  );

  static const TextStyle smallMuted = TextStyle(
    color: appTextDim, fontSize: fontXs,
  );
}

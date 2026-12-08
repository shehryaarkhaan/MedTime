import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography ported from the CSS (h1 / h2 / .sub / .eyebrow …).
abstract final class AppText {
  static const h1 = TextStyle(
    fontSize: 27,
    height: 1.18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    color: AppColors.text,
  );
  static const h2 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppColors.text,
  );
  static const sub = TextStyle(
    fontSize: 13,
    height: 1.45,
    color: AppColors.muted,
  );
  static const eyebrow = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.7,
    color: AppColors.muted,
  );
  static const brand = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.7,
    color: AppColors.text,
  );
  static const body = TextStyle(fontSize: 15, color: AppColors.text);
  static const bodyStrong = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );
  static const small = TextStyle(fontSize: 12, color: AppColors.muted);
  static const link = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );
}

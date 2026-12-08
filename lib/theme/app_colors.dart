import 'package:flutter/material.dart';

/// Design tokens ported from the `:root` CSS variables.
abstract final class AppColors {
  static const primary = Color(0xFF147D72);
  static const primaryDark = Color(0xFF0F625A);
  static const background = Color(0xFFF4F7F7);
  static const surface = Colors.white;
  static const text = Color(0xFF172321);
  static const muted = Color(0xFF71807D);
  static const line = Color(0xFFE7EEEC);
  static const soft = Color(0xFFE8F5F2);
  static const danger = Color(0xFFD95757);
  static const inputBorder = Color(0xFFDFE8E5);
  static const secondaryBorder = Color(0xFFCFE2DE);
  static const navInactive = Color(0xFF8A9693);
  static const notificationDot = Color(0xFFED7770);

  // Hero / splash
  static const heroStart = Color(0xFF147D72);
  static const heroEnd = Color(0xFF0D5F59);
  static const splashEnd = Color(0xFF094E49);
  static const onHeroMuted = Color(0xFFD5EEEA);
  static const splashAccent = Color(0xFFBDE9DF);

  // White overlays (alpha baked in)
  static const white13 = Color(0x22FFFFFF);
  static const white16 = Color(0x29FFFFFF);
  static const white22 = Color(0x38FFFFFF);
  static const white60 = Color(0x99FFFFFF);
  static const navBackground = Color(0xF5FFFFFF);

  // Status chips
  static const statusActiveBg = Color(0xFFEDF7F1);
  static const statusActiveFg = Color(0xFF39835B);
  static const statusPendingBg = Color(0xFFFFF5E7);
  static const statusPendingFg = Color(0xFFA86B18);
  static const statusDoneBg = Color(0xFFE9F5F1);
  static const statusDoneFg = Color(0xFF147D72);
}

abstract final class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x06193C36), blurRadius: 12, offset: Offset(0, 3)),
  ];
  static const hero = [
    BoxShadow(color: Color(0x12193C36), blurRadius: 24, offset: Offset(0, 8)),
  ];
  static const button = [
    BoxShadow(color: Color(0x3D147D72), blurRadius: 18, offset: Offset(0, 8)),
  ];
}

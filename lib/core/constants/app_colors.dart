// lib/core/constants/app_colors.dart

import 'package:flutter/material.dart';

class AppColors {
  // Primarios azules
  static const Color primary900 = Color(0xFF042C53);
  static const Color primary800 = Color(0xFF0C447C);
  static const Color primary700 = Color(0xFF0d2d5e);
  static const Color primary600 = Color(0xFF185FA5);
  static const Color primary500 = Color(0xFF1a4a8a);
  static const Color primary400 = Color(0xFF378ADD);
  static const Color primary300 = Color(0xFF4da6ff);
  static const Color primary200 = Color(0xFF85B7EB);
  static const Color primary100 = Color(0xFFB5D4F4);
  static const Color primary50  = Color(0xFFE6F1FB);
  
  // Superficie
  static const Color background  = Color(0xFFF0F6FF);
  static const Color surface     = Color(0xFFFFFFFF);
  static const Color surfaceBorder = Color(0xFFC8DFF5);

  // Estados
  static const Color success     = Color(0xFF22a855);
  static const Color successBg   = Color(0xFFe6f5ec);
  static const Color successBorder = Color(0xFFa8dbb8);

  static const Color error       = Color(0xFFef4444);
  static const Color errorBg     = Color(0xFFfee2e2);
  static const Color errorBorder = Color(0xFFfca5a5);

  static const Color warning     = Color(0xFFEF9F27);
  static const Color warningBg   = Color(0xFFFAEEDA);

  // Texto
  static const Color textPrimary   = Color(0xFF0d2d5e);
  static const Color textSecondary = Color(0xFF5a8fc0);
  static const Color textMuted     = Color(0xFF7a9fc0);

  // Gradiente header
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1a4a8a), Color(0xFF0d2d5e)],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1a6abf), Color(0xFF0d4a99)],
  );
}
import 'package:flutter/material.dart';

class AppColors {

  // ─────────────────────────────────────────
  // PRIMARY
  // ─────────────────────────────────────────

  static const primary50 =
      Color(0xFFE3F2FD);

  static const primary300 =
      Color(0xFF64B5F6);

  static const primary400 =
      Color(0xFF42A5F5);

  static const primary500 =
      Color(0xFF2196F3);

  static const primary700 =
      Color(0xFF1976D2);

  // ─────────────────────────────────────────
  // BACKGROUND
  // ─────────────────────────────────────────

  static const background =
      Color(0xFFF5F7FB);

  static const surface =
      Colors.white;

  static const surfaceBorder =
      Color(0xFFE5E7EB);

  // ─────────────────────────────────────────
  // TEXT
  // ─────────────────────────────────────────

  static const textPrimary =
      Color(0xFF111827);

  static const textSecondary =
      Color(0xFF4B5563);

  static const textMuted =
      Color(0xFF9CA3AF);

  // ─────────────────────────────────────────
  // SUCCESS
  // ─────────────────────────────────────────

  static const success =
      Color(0xFF16A34A);

  static const successBg =
      Color(0xFFDCFCE7);

  // ─────────────────────────────────────────
  // WARNING
  // ─────────────────────────────────────────

  static const warning =
      Color(0xFFF59E0B);

  // ─────────────────────────────────────────
  // ERROR
  // ─────────────────────────────────────────

  static const error =
      Color(0xFFDC2626);

  static const errorBg =
      Color(0xFFFEE2E2);

  static const errorBorder =
      Color(0xFFFCA5A5);

  // ─────────────────────────────────────────
  // BUTTONS
  // ─────────────────────────────────────────

  static const buttonDisabled =
      Color(0xFFCBD5E1);

  // ─────────────────────────────────────────
  // GRADIENTS
  // ─────────────────────────────────────────

  static const headerGradient =
      LinearGradient(

    begin: Alignment.topLeft,

    end: Alignment.bottomRight,

    colors: [

      primary700,

      primary500,
    ],
  );
}
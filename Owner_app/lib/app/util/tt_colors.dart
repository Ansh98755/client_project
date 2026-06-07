import 'package:flutter/material.dart';

/// TrimTime design-system color palette.
/// All screens import from here — never hardcode hex values in widget files.
abstract final class TtColors {
  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color brand = Color(0xFF534AB7);
  static const Color brandDark = Color(0xFF26215C);
  static const Color brandLight = Color(0xFFEEEDFE);
  static const Color brandMid = Color(0xFF7F77DD);
  static const Color brand100 = Color(0xFFCECBF6);

  // ── Teal / Success ─────────────────────────────────────────────────────────
  static const Color teal = Color(0xFF0F6E56);
  static const Color tealLight = Color(0xFFE1F5EE);
  static const Color tealMid = Color(0xFF1D9E75);

  // ── Amber / Warning ────────────────────────────────────────────────────────
  static const Color amberLight = Color(0xFFFAEEDA);
  static const Color amberMid = Color(0xFFEF9F27);

  // ── Red / Error ────────────────────────────────────────────────────────────
  static const Color redLight = Color(0xFFFCEBEB);
  static const Color redMid = Color(0xFFE24B4A);
  static const Color red = Color(0xFFA32D2D);

  // ── Neutrals ───────────────────────────────────────────────────────────────
  static const Color surface = Color(0xFFFFFFFF);
  static const Color bg = Color(0xFFF7F6F2);
  static const Color grayLight = Color(0xFFF1EFE8);

  // ── Text ───────────────────────────────────────────────────────────────────
  static const Color text = Color(0xFF2C2C2A);
  static const Color text2 = Color(0xFF888780);
  static const Color text3 = Color(0xFFB4B2A9);

  // ── Border ─────────────────────────────────────────────────────────────────
  static const Color borderDef = Color(0xFFD3D1C7);

  // ── Overlay (auto-save toast background — rgba 44,44,42 / 0.88) ───────────
  static const Color toastBg = Color(0xE02C2C2A);
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tt_colors.dart';
import 'tt_theme.dart';

/// TrimTime design-system text styles — all DM Sans.
///
/// Naming convention:
///   `TtTextStyles.role`   e.g. `TtTextStyles.stepTag`, `TtTextStyles.inputText`
///
/// All styles are getters (not const) because GoogleFonts.dmSans returns a
/// new TextStyle instance from the font registry each time.
abstract final class TtTextStyles {
  // ── Step header ────────────────────────────────────────────────────────────

  /// "STEP 1 OF 8 — ACCOUNT" — 10px w600 brand purple, 0.5 letter-spacing
  static TextStyle get stepTag => GoogleFonts.dmSans(
        fontSize: TtTheme.fontMicro,
        fontWeight: FontWeight.w600,
        color: TtColors.brand,
        letterSpacing: 0.5,
      );

  /// "Create your account" — 19px w700 primary text, line-height 1.2
  static TextStyle get stepTitle => GoogleFonts.dmSans(
        fontSize: TtTheme.fontStep,
        fontWeight: FontWeight.w700,
        color: TtColors.text,
        height: 1.2,
      );

  /// "Join TrimTime as a beauty professional" — 12px w400 secondary text
  static TextStyle get stepSubtitle => GoogleFonts.dmSans(
        fontSize: TtTheme.fontSmall,
        fontWeight: FontWeight.w400,
        color: TtColors.text2,
        height: 1.4,
      );

  // ── Form labels ────────────────────────────────────────────────────────────

  /// "FULL NAME", "EMAIL ADDRESS", etc. — 10px w600 secondary text
  static TextStyle get fieldLabel => GoogleFonts.dmSans(
        fontSize: TtTheme.fontMicro,
        fontWeight: FontWeight.w600,
        color: TtColors.text2,
        letterSpacing: 0.4,
      );

  // ── Input text ─────────────────────────────────────────────────────────────

  /// User-typed text inside any input — 14px w400 primary text
  static TextStyle get inputText => GoogleFonts.dmSans(
        fontSize: TtTheme.fontInput,
        fontWeight: FontWeight.w400,
        color: TtColors.text,
      );

  /// Placeholder / hint text inside any input — 14px secondary-light
  static TextStyle get inputHint => GoogleFonts.dmSans(
        fontSize: TtTheme.fontInput,
        color: TtColors.text3,
      );

  /// Inline validation error — 11px kRed
  static TextStyle get fieldError => GoogleFonts.dmSans(
        fontSize: TtTheme.fontCaption,
        color: TtColors.red,
      );

  // ── Password strength label ────────────────────────────────────────────────

  /// Weak / Medium strength label — 10px w400
  static TextStyle get strengthNormal => GoogleFonts.dmSans(
        fontSize: TtTheme.fontMicro,
        fontWeight: FontWeight.w400,
      );

  /// Strong password label — 10px w600
  static TextStyle get strengthStrong => GoogleFonts.dmSans(
        fontSize: TtTheme.fontMicro,
        fontWeight: FontWeight.w600,
      );

  // ── OTP info box ───────────────────────────────────────────────────────────

  /// Body text inside the teal info box — 12px secondary text, line-height 1.5
  static TextStyle get otpInfo => GoogleFonts.dmSans(
        fontSize: TtTheme.fontSmall,
        color: TtColors.text2,
        height: 1.5,
      );

  // ── CTA button ─────────────────────────────────────────────────────────────

  /// "Send OTP & Continue →" — 14px w600 white
  static TextStyle get ctaLabel => GoogleFonts.dmSans(
        fontSize: TtTheme.fontInput,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.1,
      );

  // ── Sign-in link ───────────────────────────────────────────────────────────

  /// "Already registered?" — 12px secondary text
  static TextStyle get signInPrompt => GoogleFonts.dmSans(
        fontSize: TtTheme.fontSmall,
        color: TtColors.text2,
      );

  /// "Sign in" — 12px w600 brand purple, no underline
  static TextStyle get signInAction => GoogleFonts.dmSans(
        fontSize: TtTheme.fontSmall,
        fontWeight: FontWeight.w600,
        color: TtColors.brand,
        decoration: TextDecoration.none,
      );

  // ── OTP screen ────────────────────────────────────────────────────────────

  /// Digit inside each OTP cell — DM Mono 22px w700 primary text
  static TextStyle get otpDigit => GoogleFonts.dmMono(
        fontSize: TtTheme.fontOtp,
        fontWeight: FontWeight.w700,
        color: TtColors.text,
      );

  /// "OTP expires in" wrapper — 12px secondary text
  static TextStyle get timerBody => GoogleFonts.dmSans(
        fontSize: TtTheme.fontSmall,
        color: TtColors.text2,
      );

  /// Countdown digits — 12px w600 red
  static TextStyle get timerCountdown => GoogleFonts.dmSans(
        fontSize: TtTheme.fontSmall,
        fontWeight: FontWeight.w600,
        color: TtColors.red,
      );

  /// "Resend OTP" link — 12px w600 brand purple
  static TextStyle get resendLink => GoogleFonts.dmSans(
        fontSize: TtTheme.fontSmall,
        fontWeight: FontWeight.w600,
        color: TtColors.brand,
      );

  /// "← Change number" ghost button — 12px w400 secondary text
  static TextStyle get changeNumber => GoogleFonts.dmSans(
        fontSize: TtTheme.fontSmall,
        fontWeight: FontWeight.w400,
        color: TtColors.text2,
      );

  /// Warning info box body — 12px secondary text, line-height 1.5
  static TextStyle get warningBody => GoogleFonts.dmSans(
        fontSize: TtTheme.fontSmall,
        color: TtColors.text2,
        height: 1.5,
      );

  // ── Toast ──────────────────────────────────────────────────────────────────

  /// Auto-save toast body — 11px white
  static TextStyle get toast => GoogleFonts.dmSans(
        fontSize: TtTheme.fontCaption,
        color: Colors.white,
      );
}

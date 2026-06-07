/// TrimTime design-system spacing, radius, and sizing tokens.
/// Import this wherever you need layout constants.
abstract final class TtTheme {
  // ── Border radii ───────────────────────────────────────────────────────────
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusPill = 100.0;

  // ── Page / Component spacing ───────────────────────────────────────────────
  static const double pagePad = 16.0;   // horizontal screen padding
  static const double fieldGap = 12.0;  // vertical gap between field groups
  static const double labelGap = 4.0;   // gap: field label → input box
  static const double inlineGap = 8.0;  // gap: siblings in a row

  // ── Fixed component heights ────────────────────────────────────────────────
  static const double inputHeight = 42.0;
  static const double ctaHeight = 48.0;

  // ── Typography scale ───────────────────────────────────────────────────────
  static const double fontMicro = 10.0;
  static const double fontCaption = 11.0;
  static const double fontSmall = 12.0;
  static const double fontBody = 13.0;
  static const double fontInput = 14.0;
  static const double fontStep = 19.0;
  static const double fontOtp = 22.0;    // DM Mono digit inside each OTP cell

  // ── Step-progress dot sizes ────────────────────────────────────────────────
  static const double dotActiveW = 22.0;
  static const double dotDoneW = 16.0;
  static const double dotFutureW = 7.0;
  static const double dotHeight = 5.0;
  static const double dotRadius = 3.0;
  static const double dotGap = 5.0;

  // ── Specific component dims ────────────────────────────────────────────────
  static const double dialCodeW = 68.0;     // country-code field width
  static const double strengthBarH = 3.0;   // password-strength bar height
  static const double strengthBarGap = 4.0;
  static const double strengthBarRadius = 2.0;

  // ── Account-type screen ────────────────────────────────────────────────────
  static const double pagePadTopAccountType = 20.0; // scroll area top pad
  static const double cardGap = 10.0;               // gap between the two type cards
  static const double cardGridMb = 16.0;            // card grid margin-bottom

  // ── OTP cell dims ──────────────────────────────────────────────────────────
  static const double otpCellW = 44.0;
  static const double otpCellH = 52.0;
  static const double otpCellGap = 8.0;
  static const double otpGridVMargin = 16.0; // top + bottom margin on grid
  static const double pagePadTopOtp = 24.0;  // OTP screen scroll area top pad
}

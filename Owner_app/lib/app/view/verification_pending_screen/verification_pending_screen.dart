// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:owner/app/helper/router.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Screen 8 — Verification Pending  (Step 8 of 8)
// ─────────────────────────────────────────────────────────────────────────────

class VerificationPendingScreen extends StatefulWidget {
  const VerificationPendingScreen({super.key});

  @override
  State<VerificationPendingScreen> createState() => _VerificationPendingScreenState();
}

class _VerificationPendingScreenState extends State<VerificationPendingScreen>
    with SingleTickerProviderStateMixin {
  // ── Tokens ──────────────────────────────────────────────────────────────────
  static const Color kBrand      = Color(0xFF534AB7);
  static const Color kTeal       = Color(0xFF0F6E56);
  static const Color kTealLight  = Color(0xFFE1F5EE);
  static const Color kTealMid    = Color(0xFF1D9E75);
  static const Color kAmber      = Color(0xFF854F0B);
  static const Color kAmberLight = Color(0xFFFAEEDA);
  static const Color kSurface    = Color(0xFFFFFFFF);
  static const Color kBg         = Color(0xFFF7F6F2);
  static const Color kText       = Color(0xFF2C2C2A);
  static const Color kText2      = Color(0xFF888780);
  static const Color kBorderDef  = Color(0xFFD3D1C7);
  static const Color kGrayLight  = Color(0xFFF1EFE8);
  static const Color kGray       = Color(0xFF5F5E5A);
  static const double kRadiusMd  = 12.0;

  late final String _salonName;

  late final AnimationController _entranceCtrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _salonName = Get.arguments is String ? Get.arguments as String : 'Your Salon';

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));
    _entranceCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut));
    _entranceCtrl.forward();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _opacityAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStepHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                      child: _buildContent(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: kSurface,
        border: Border(bottom: BorderSide(color: kBorderDef, width: 1.0)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // All 9 dots DONE (tealMid)
          Row(
            children: List.generate(9, (i) => Padding(
              padding: EdgeInsets.only(right: i < 8 ? 5.0 : 0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.ease,
                width: 16.0, height: 5.0,
                decoration: BoxDecoration(
                  color: kTealMid,
                  borderRadius: BorderRadius.circular(3.0),
                ),
              ),
            )),
          ),
          const SizedBox(height: 10),
          // Tag uses kTeal (not kBrand) on this screen
          Text('STEP 8 OF 8 — SUBMITTED',
              style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w600, color: kTeal, letterSpacing: 0.5)),
          const SizedBox(height: 3),
          Text("You're almost live! 🎉",
              style: GoogleFonts.dmSans(fontSize: 19, fontWeight: FontWeight.w700, color: kText, height: 1.2)),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Icon circle
        Container(
          width: 80, height: 80,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: kTealLight),
          child: const Center(child: Text('📋', style: TextStyle(fontSize: 36))),
        ),
        const SizedBox(height: 12),

        Text('Profile under review',
            style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w700, color: kText),
            textAlign: TextAlign.center),
        const SizedBox(height: 8),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            '$_salonName has been submitted. Our team will verify your business details within 24 hours.',
            style: GoogleFonts.dmSans(fontSize: 13, color: kText2, height: 1.6),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),

        // Steps card
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorderDef, width: 1.0),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildVerifyStep(
                num: '✓', numBg: kTealLight, numColor: kTeal,
                bold: 'Account created', rest: ' — email & mobile verified',
                hasBorder: true,
              ),
              _buildVerifyStep(
                num: '✓', numBg: kTealLight, numColor: kTeal,
                bold: 'Profile submitted', rest: ' — 4 photos, address & hours saved',
                hasBorder: true,
              ),
              _buildVerifyStep(
                num: '2', numBg: kAmberLight, numColor: kAmber,
                bold: 'Admin review', rest: ' — usually within 24 hours',
                hasBorder: true,
              ),
              _buildVerifyStep(
                num: '3', numBg: kGrayLight, numColor: kGray,
                bold: 'Go live', rest: ' — customers can discover and book you',
                hasBorder: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // CTA button
        SizedBox(
          width: double.infinity, height: 48,
          child: ElevatedButton(
            onPressed: () => Get.offAllNamed(AppRouter.getOwnerDashboardRoute()),
            style: ElevatedButton.styleFrom(
              backgroundColor: kBrand, foregroundColor: Colors.white, elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
            ),
            child: Text('Start adding services & staff →',
                style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
          ),
        ),
        const SizedBox(height: 10),

        Text("We'll email raju@trimtime.in when your profile is approved",
            style: GoogleFonts.dmSans(fontSize: 11, color: kText2),
            textAlign: TextAlign.center),
      ],
    );
  }

  Widget _buildVerifyStep({
    required String num,
    required Color numBg,
    required Color numColor,
    required String bold,
    required String rest,
    required bool hasBorder,
  }) {
    return Container(
      decoration: hasBorder
          ? const BoxDecoration(border: Border(bottom: BorderSide(color: kBorderDef, width: 1.0)))
          : null,
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 24, height: 24,
            decoration: BoxDecoration(shape: BoxShape.circle, color: numBg),
            child: Center(child: Text(num,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: numColor))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.dmSans(fontSize: 12, color: kText2, height: 1.3),
                children: [
                  TextSpan(text: bold, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2C2C2A))),
                  TextSpan(text: rest),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

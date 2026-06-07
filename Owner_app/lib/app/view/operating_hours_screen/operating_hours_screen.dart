// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:owner/app/helper/router.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Models
// ─────────────────────────────────────────────────────────────────────────────

class DayHours {
  final bool isOpen;
  final TimeOfDay openTime;
  final TimeOfDay closeTime;
  const DayHours({required this.isOpen, required this.openTime, required this.closeTime});
  DayHours copyWith({bool? isOpen, TimeOfDay? openTime, TimeOfDay? closeTime}) => DayHours(
    isOpen: isOpen ?? this.isOpen,
    openTime: openTime ?? this.openTime,
    closeTime: closeTime ?? this.closeTime,
  );
}

class OperatingHoursModel {
  final List<DayHours> days;
  final TimeOfDay lunchStart;
  final TimeOfDay lunchEnd;
  const OperatingHoursModel({required this.days, required this.lunchStart, required this.lunchEnd});
}

// ─────────────────────────────────────────────────────────────────────────────
// Screen 6 — Operating Hours  (Step 6 of 8)
// ─────────────────────────────────────────────────────────────────────────────

class OperatingHoursScreen extends StatefulWidget {
  const OperatingHoursScreen({super.key});

  @override
  State<OperatingHoursScreen> createState() => _OperatingHoursScreenState();
}

class _OperatingHoursScreenState extends State<OperatingHoursScreen>
    with SingleTickerProviderStateMixin {
  // ── Tokens ──────────────────────────────────────────────────────────────────
  static const Color kBrand     = Color(0xFF534AB7);
  static const Color kBrandDark = Color(0xFF26215C);
  static const Color kTealMid   = Color(0xFF1D9E75);
  static const Color kSurface   = Color(0xFFFFFFFF);
  static const Color kBg        = Color(0xFFF7F6F2);
  static const Color kText      = Color(0xFF2C2C2A);
  static const Color kText2     = Color(0xFF888780);
  static const Color kText3     = Color(0xFFB4B2A9);
  static const Color kBorderDef = Color(0xFFD3D1C7);
  static const Color kGrayLight = Color(0xFFF1EFE8);
  static const double kRadiusMd  = 12.0;
  static const double kRadiusPill= 100.0;
  static const double kPagePad   = 16.0;
  static const double kFieldGap  = 12.0;

  // ── Photos received from ShopImagesScreen ───────────────────────────────────
  List<XFile> _photos = [];

  // ── State ───────────────────────────────────────────────────────────────────
  final List<DayHours> _days = [
    DayHours(isOpen: true,  openTime: TimeOfDay(hour: 9,  minute: 0), closeTime: TimeOfDay(hour: 20, minute: 0)),
    DayHours(isOpen: true,  openTime: TimeOfDay(hour: 9,  minute: 0), closeTime: TimeOfDay(hour: 20, minute: 0)),
    DayHours(isOpen: true,  openTime: TimeOfDay(hour: 9,  minute: 0), closeTime: TimeOfDay(hour: 20, minute: 0)),
    DayHours(isOpen: true,  openTime: TimeOfDay(hour: 9,  minute: 0), closeTime: TimeOfDay(hour: 20, minute: 0)),
    DayHours(isOpen: true,  openTime: TimeOfDay(hour: 9,  minute: 0), closeTime: TimeOfDay(hour: 20, minute: 0)),
    DayHours(isOpen: true,  openTime: TimeOfDay(hour: 10, minute: 0), closeTime: TimeOfDay(hour: 18, minute: 0)),
    DayHours(isOpen: false, openTime: TimeOfDay(hour: 9,  minute: 0), closeTime: TimeOfDay(hour: 17, minute: 0)),
  ];
  TimeOfDay _lunchStart = const TimeOfDay(hour: 13, minute: 0);
  TimeOfDay _lunchEnd   = const TimeOfDay(hour: 14, minute: 0);

  static const List<String> _dayNames = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];

  late final AnimationController _entranceCtrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    // Receive photos forwarded from ShopImagesScreen.
    final args = Get.arguments;
    if (args is List<XFile>) {
      _photos = args;
    }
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

  String _formatTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  void _handleNext() {
    if (!_days.any((d) => d.isOpen)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please set at least one open day',
            style: GoogleFonts.dmSans(fontSize: 11, color: Colors.white)),
        backgroundColor: const Color(0xE02C2C2A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusPill)),
        margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
        duration: const Duration(milliseconds: 2200),
        elevation: 0,
      ));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('✓ Progress saved automatically',
          style: GoogleFonts.dmSans(fontSize: 11, color: Colors.white)),
      backgroundColor: const Color(0xE02C2C2A),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusPill)),
      margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
      duration: const Duration(milliseconds: 2200),
      elevation: 0,
    ));
    // Bundle hours + photos so ReviewScreen can upload and submit in one shot.
    Get.toNamed(AppRouter.getReviewRoute2(), arguments: {
      'hours': OperatingHoursModel(days: _days, lunchStart: _lunchStart, lunchEnd: _lunchEnd),
      'photos': _photos,
    });
  }

  // ─────────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      resizeToAvoidBottomInset: true,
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
                    padding: const EdgeInsets.all(kPagePad),
                    child: _buildContent(),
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
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(9, (i) {
              final double w = i < 6 ? 16.0 : (i == 6 ? 22.0 : 7.0);
              final Color c = i < 6 ? kTealMid : (i == 6 ? kBrand : kBorderDef);
              return Padding(
                padding: EdgeInsets.only(right: i < 8 ? 5.0 : 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.ease,
                  width: w, height: 5.0,
                  decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3.0)),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Text('STEP 6 OF 8 — HOURS',
              style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w600, color: kBrand, letterSpacing: 0.5)),
          const SizedBox(height: 3),
          Text('When are you open?',
              style: GoogleFonts.dmSans(fontSize: 19, fontWeight: FontWeight.w700, color: kText, height: 1.2)),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Days card
        Container(
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorderDef, width: 1.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: List.generate(7, (i) => _buildDayRow(i)),
          ),
        ),
        const SizedBox(height: kFieldGap),

        // Lunch label
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('LUNCH BREAK (APPLIES TO ALL COUNTERS)',
              style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: kText3, letterSpacing: 0.9)),
        ),
        const SizedBox(height: 8),

        // Lunch card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: kGrayLight,
            borderRadius: BorderRadius.circular(kRadiusMd),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Daily lunch break',
                  style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
              Row(
                children: [
                  _buildTimePicker(
                    time: _lunchStart,
                    onChanged: (t) => setState(() => _lunchStart = t),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text('–', style: GoogleFonts.dmSans(fontSize: 11, color: kText3)),
                  ),
                  _buildTimePicker(
                    time: _lunchEnd,
                    onChanged: (t) => setState(() => _lunchEnd = t),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: kFieldGap),

        // Button row
        Row(
          children: [
            Expanded(child: SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kText,
                  side: const BorderSide(color: kBorderDef, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
                ).copyWith(overlayColor: WidgetStateProperty.resolveWith(
                    (s) => s.contains(WidgetState.pressed) ? kGrayLight : null)),
                child: Text('← Back', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: kText)),
              ),
            )),
            const SizedBox(width: 8),
            Expanded(child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _handleNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBrand, foregroundColor: Colors.white, elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
                ).copyWith(overlayColor: WidgetStateProperty.resolveWith(
                    (s) => s.contains(WidgetState.pressed) ? kBrandDark : null)),
                child: Text('Review Profile →', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            )),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDayRow(int i) {
    final day = _days[i];
    final isLast = i == 6;
    return Container(
      decoration: isLast ? null : const BoxDecoration(
        border: Border(bottom: BorderSide(color: kBorderDef, width: 1.0)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(_dayNames[i],
                style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w500,
                    color: day.isOpen ? kText : kText2)),
          ),
          if (day.isOpen)
            Expanded(
              child: Row(
                children: [
                  _buildTimePicker(
                    time: day.openTime,
                    onChanged: (t) => setState(() => _days[i] = day.copyWith(openTime: t)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text('–', style: GoogleFonts.dmSans(fontSize: 11, color: kText3)),
                  ),
                  _buildTimePicker(
                    time: day.closeTime,
                    onChanged: (t) => setState(() => _days[i] = day.copyWith(closeTime: t)),
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: Center(
                child: Text('Closed', style: GoogleFonts.dmSans(fontSize: 11, color: kText3)),
              ),
            ),
          _buildDayToggle(isOn: day.isOpen, onTap: () {
            setState(() => _days[i] = day.copyWith(isOpen: !day.isOpen));
          }),
        ],
      ),
    );
  }

  Widget _buildTimePicker({required TimeOfDay time, required ValueChanged<TimeOfDay> onChanged}) {
    return GestureDetector(
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: time);
        if (picked != null) onChanged(picked);
      },
      child: Text(
        _formatTime(time),
        style: GoogleFonts.dmSans(fontSize: 12, color: kText2),
      ),
    );
  }

  Widget _buildDayToggle({required bool isOn, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.ease,
        width: 36, height: 20,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isOn ? kTealMid : kBorderDef,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.ease,
          alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 16, height: 16,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

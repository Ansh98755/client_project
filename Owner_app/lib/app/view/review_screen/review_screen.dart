// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:owner/app/backend/api/api.dart';
import 'package:owner/app/backend/parse/onboarding_parse.dart';
import 'package:owner/app/helper/router.dart';
import 'package:owner/app/view/operating_hours_screen/operating_hours_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Painters (reused from Screen 4)
// ─────────────────────────────────────────────────────────────────────────────

class _MapGridPainter extends CustomPainter {
  final double gridSize;
  final Color lineColor;
  const _MapGridPainter({required this.gridSize, required this.lineColor});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = lineColor..strokeWidth = 1.0;
    for (double x = 0; x < size.width; x += gridSize) { canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint); }
    for (double y = 0; y < size.height; y += gridSize) { canvas.drawLine(Offset(0, y), Offset(size.width, y), paint); }
  }
  @override
  bool shouldRepaint(_MapGridPainter old) => old.gridSize != gridSize || old.lineColor != lineColor;
}

class _MapPinPainter extends CustomPainter {
  final Color pinColor;
  const _MapPinPainter({required this.pinColor});
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 32.0, size.height / 40.0);
    final path = Path()
      ..moveTo(16, 0)
      ..cubicTo(7.163, 0, 0, 7.163, 0, 16)
      ..cubicTo(0, 28, 16, 40, 16, 40)
      ..cubicTo(16, 40, 32, 28, 32, 16)
      ..cubicTo(32, 7.163, 24.837, 0, 16, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = pinColor..style = PaintingStyle.fill);
    canvas.drawCircle(const Offset(16, 16), 7, Paint()..color = Colors.white..style = PaintingStyle.fill);
  }
  @override
  bool shouldRepaint(_MapPinPainter old) => old.pinColor != pinColor;
}

// ─────────────────────────────────────────────────────────────────────────────
// Screen 7 — Review & Submit  (Step 7 of 8)
// ─────────────────────────────────────────────────────────────────────────────

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen>
    with SingleTickerProviderStateMixin {
  // ── Tokens ──────────────────────────────────────────────────────────────────
  static const Color kBrand      = Color(0xFF534AB7);
  static const Color kTeal       = Color(0xFF0F6E56);
  static const Color kTealLight  = Color(0xFFE1F5EE);
  static const Color kTealMid    = Color(0xFF1D9E75);
  static const Color kSurface    = Color(0xFFFFFFFF);
  static const Color kBg         = Color(0xFFF7F6F2);
  static const Color kText       = Color(0xFF2C2C2A);
  static const Color kText2      = Color(0xFF888780);
  static const Color kText3      = Color(0xFFB4B2A9);
  static const Color kBorderDef  = Color(0xFFD3D1C7);
  static const Color kMapGradStart = Color(0xFFD4E8D4);
  static const Color kMapGradMid   = Color(0xFFB8D4B8);
  static const Color kMapGradEnd   = Color(0xFF9CBC9C);
  static const Color kGray         = Color(0xFF5F5E5A);
  static const double kRadiusSm  = 8.0;
  static const double kRadiusMd  = 12.0;
  static const double kPagePad   = 16.0;

  bool _isLoading = false;

  late final AnimationController _entranceCtrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

  // Received data (use defaults if navigation bypassed)
  OperatingHoursModel _hours = OperatingHoursModel(
    days: List.generate(7, (i) => DayHours(
      isOpen: i < 5,
      openTime: const TimeOfDay(hour: 9, minute: 0),
      closeTime: const TimeOfDay(hour: 20, minute: 0),
    )),
    lunchStart: const TimeOfDay(hour: 13, minute: 0),
    lunchEnd: const TimeOfDay(hour: 14, minute: 0),
  );
  List<XFile> _photos = [];

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is Map) {
      final hours = args['hours'];
      if (hours is OperatingHoursModel) _hours = hours;
      final photos = args['photos'];
      if (photos is List<XFile>) _photos = photos;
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

  // ── Schedule serialisation ───────────────────────────────────────────────────

  static const List<String> _dayKeys = [
    'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday',
  ];

  String _to24h(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Map<String, dynamic> _buildSchedule() {
    final schedule = <String, dynamic>{};
    for (int i = 0; i < 7; i++) {
      final day = _hours.days[i];
      schedule[_dayKeys[i]] = {
        'is_open': day.isOpen,
        'open':    _to24h(day.openTime),
        'close':   _to24h(day.closeTime),
      };
    }
    schedule['lunch'] = {
      'start': _to24h(_hours.lunchStart),
      'end':   _to24h(_hours.lunchEnd),
    };
    return schedule;
  }

  // ── Submit handler ───────────────────────────────────────────────────────────

  Future<void> _handleSubmit() async {
    setState(() => _isLoading = true);

    final parser = Get.find<OnboardingParser>();

    // 1. Upload photos one-by-one and collect the returned image_name values.
    final photoUrls = <String>[];
    for (final photo in _photos) {
      final url = await parser.uploadSalonPhoto(photo);
      if (url != null) photoUrls.add(url);
    }

    // 2. POST salon registration with all accumulated data.
    final response = await parser.registerSalon(
      photoUrls: photoUrls,
      schedule:  _buildSchedule(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.statusCode == 200 || response.statusCode == 201) {
      parser.saveOnboardingStep(8);
      Get.offAllNamed(AppRouter.getOwnerDashboardRoute());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          response.statusText ?? ApiService.connectionIssue,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFFE24B4A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
        duration: const Duration(milliseconds: 3000),
        elevation: 0,
      ));
    }
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $p';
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
              final double w = i < 7 ? 16.0 : (i == 7 ? 22.0 : 7.0);
              final Color c = i < 7 ? kTealMid : (i == 7 ? kBrand : kBorderDef);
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
          Text('STEP 7 OF 8 — REVIEW',
              style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w600, color: kBrand, letterSpacing: 0.5)),
          const SizedBox(height: 3),
          Text('Review & go live',
              style: GoogleFonts.dmSans(fontSize: 19, fontWeight: FontWeight.w700, color: kText, height: 1.2)),
          const SizedBox(height: 3),
          Text('Check everything before submitting for review',
              style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w400, color: kText2, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionCard(
          title: 'ACCOUNT',
          onEdit: () => Get.offAllNamed(AppRouter.getInitialRoute()),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Raju Thakur · raju@trimtime.in',
                style: GoogleFonts.dmSans(fontSize: 13, color: kText, height: 1.5)),
            const SizedBox(height: 2),
            Row(children: [
              Text('+91 9876543210 · ',
                  style: GoogleFonts.dmSans(fontSize: 12, color: kText2)),
              Text('● Verified',
                  style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: kTeal)),
            ]),
          ]),
        ),
        _buildSectionCard(
          title: 'ACCOUNT TYPE',
          onEdit: () => Get.toNamed(AppRouter.getAccountTypeRoute()),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('🏪 Salon Owner',
                style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
            const SizedBox(height: 2),
            Text('Staff Management + Counter Setup enabled',
                style: GoogleFonts.dmSans(fontSize: 12, color: kText2)),
          ]),
        ),
        _buildSectionCard(
          title: 'BUSINESS',
          onEdit: () => Get.toNamed(AppRouter.getBusinessIdentityRoute()),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('The Fade Studio',
                style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
            const SizedBox(height: 2),
            Text('Men · At Shop · 25 km home radius',
                style: GoogleFonts.dmSans(fontSize: 12, color: kText2)),
          ]),
        ),
        _buildSectionCard(
          title: 'LOCATION',
          onEdit: () => Get.toNamed(AppRouter.getLocationMapRoute()),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Mini map
            Container(
              height: 80,
              margin: const EdgeInsets.only(top: 4, bottom: 8),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(kRadiusMd),
                border: Border.all(color: kBorderDef, width: 1.0),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [kMapGradStart, kMapGradMid, kMapGradEnd],
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: 0.12,
                    child: CustomPaint(
                      painter: const _MapGridPainter(gridSize: 28, lineColor: kGray),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  Center(
                    child: CustomPaint(
                      size: const Size(22, 28),
                      painter: const _MapPinPainter(pinColor: kBrand),
                    ),
                  ),
                ],
              ),
            ),
            Text('47 MG Road, Hazira, Gwalior 474003',
                style: GoogleFonts.dmSans(fontSize: 12, color: kText)),
          ]),
        ),
        _buildSectionCard(
          title: 'SHOP PHOTOS (4 UPLOADED)',
          onEdit: () => Get.toNamed(AppRouter.getShopImagesRoute()),
          child: _buildPhotoStrip(),
        ),
        _buildSectionCard(
          title: 'OPERATING HOURS',
          onEdit: () => Get.toNamed(AppRouter.getOperatingHoursRoute()),
          child: _buildHoursSummary(),
        ),

        // Teal info box
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: kTealLight,
            borderRadius: BorderRadius.circular(kRadiusSm),
            border: const Border(left: BorderSide(color: kTealMid, width: 3)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.dmSans(fontSize: 12, color: kText2, height: 1.5),
              children: [
                const TextSpan(text: 'After submitting, our team reviews your profile within '),
                TextSpan(text: '24 hours', style: const TextStyle(fontWeight: FontWeight.w700, color: kText)),
                const TextSpan(text: '. You can add services and staff while waiting.'),
              ],
            ),
          ),
        ),

        // Submit button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: kBrand, foregroundColor: Colors.white, elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
            ),
            child: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('🚀 Submit for Review',
                    style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSectionCard({required String title, required VoidCallback onEdit, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorderDef, width: 1.0),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700,
                      color: kText3, letterSpacing: 0.7)),
              GestureDetector(
                onTap: onEdit,
                child: Text('Edit',
                    style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: kBrand)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildPhotoStrip() {
    final colors = [const Color(0xFF6E8E5A), const Color(0xFF8A7AC8), const Color(0xFFC4A25A), const Color(0xFF7AACCF)];
    return Row(
      children: List.generate(4, (i) {
        return Container(
          width: 50, height: 50,
          margin: EdgeInsets.only(right: i < 3 ? 6.0 : 0),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(kRadiusSm),
            color: colors[i],
          ),
          child: i == 0
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: colors[0]),
                    Positioned(
                      bottom: 0, left: 0, right: 0,
                      child: Container(
                        height: 14,
                        color: kBrand,
                        alignment: Alignment.center,
                        child: Text('COVER',
                            style: GoogleFonts.dmSans(fontSize: 7, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.4)),
                      ),
                    ),
                  ],
                )
              : null,
        );
      }),
    );
  }

  Widget _buildHoursSummary() {
    // Build Mon-Fri summary, Sat, Sun, Lunch
    final monFriOpen = _hours.days[0];
    final sat = _hours.days[5];
    final sun = _hours.days[6];

    return RichText(
      text: TextSpan(
        style: GoogleFonts.dmSans(fontSize: 12, color: kText, height: 1.7),
        children: [
          TextSpan(text: 'Mon–Fri: ${_formatTime(monFriOpen.openTime)} – ${_formatTime(monFriOpen.closeTime)}\n'),
          TextSpan(text: 'Saturday: ${_formatTime(sat.openTime)} – ${_formatTime(sat.closeTime)}\n'),
          TextSpan(
            text: 'Sunday: ',
          ),
          TextSpan(
            text: sun.isOpen
                ? '${_formatTime(sun.openTime)} – ${_formatTime(sun.closeTime)}'
                : 'Closed',
            style: TextStyle(color: sun.isOpen ? kText : kText2),
          ),
          TextSpan(text: '\nLunch: ${_formatTime(_hours.lunchStart)} – ${_formatTime(_hours.lunchEnd)}'),
        ],
      ),
    );
  }
}

// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:owner/app/backend/parse/onboarding_parse.dart';
import 'package:owner/app/helper/router.dart';
import 'package:owner/app/view/business_identity_screen/business_identity_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Model — passed forward to Screen 5
// ─────────────────────────────────────────────────────────────────────────────

class LocationModel {
  final double lat;
  final double lng;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String postalCode;
  final String state;
  final double geocodeConfidence;

  const LocationModel({
    required this.lat,
    required this.lng,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.postalCode,
    required this.state,
    required this.geocodeConfidence,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Map grid painter — 28×28px grid at 12% opacity
// ─────────────────────────────────────────────────────────────────────────────

class _MapGridPainter extends CustomPainter {
  final double gridSize;
  final Color lineColor;

  const _MapGridPainter({required this.gridSize, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_MapGridPainter old) =>
      old.gridSize != gridSize || old.lineColor != lineColor;
}

// ─────────────────────────────────────────────────────────────────────────────
// Map pin painter — replicates SVG teardrop (viewBox 0 0 32 40)
// ─────────────────────────────────────────────────────────────────────────────

class _MapPinPainter extends CustomPainter {
  final Color pinColor;
  const _MapPinPainter({required this.pinColor});

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 32.0;
    final scaleY = size.height / 40.0;
    canvas.scale(scaleX, scaleY);

    final pinPaint = Paint()
      ..color = pinColor
      ..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(16, 0);
    path.cubicTo(7.163, 0, 0, 7.163, 0, 16);
    path.cubicTo(0, 28, 16, 40, 16, 40);
    path.cubicTo(16, 40, 32, 28, 32, 16);
    path.cubicTo(32, 7.163, 24.837, 0, 16, 0);
    path.close();
    canvas.drawPath(path, pinPaint);

    final circlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(16, 16), 7, circlePaint);
  }

  @override
  bool shouldRepaint(_MapPinPainter old) => old.pinColor != pinColor;
}

// ─────────────────────────────────────────────────────────────────────────────
// Screen — Step 4: Location & Map
// Route: /onboarding/location-map
// ─────────────────────────────────────────────────────────────────────────────

class LocationMapScreen extends StatefulWidget {
  const LocationMapScreen({super.key});

  @override
  State<LocationMapScreen> createState() => _LocationMapScreenState();
}

class _LocationMapScreenState extends State<LocationMapScreen>
    with SingleTickerProviderStateMixin {
  // ── Design tokens ───────────────────────────────────────────────────────────
  static const Color kBrand       = Color(0xFF534AB7);
  static const Color kBrandDark   = Color(0xFF26215C);
  static const Color kTeal        = Color(0xFF0F6E56);
  static const Color kTealLight   = Color(0xFFE1F5EE);
  static const Color kTealMid     = Color(0xFF1D9E75);
  static const Color kAmberLight  = Color(0xFFFAEEDA);
  static const Color kAmberMid    = Color(0xFFEF9F27);
  static const Color kRedLight    = Color(0xFFFCEBEB);
  static const Color kRedMid      = Color(0xFFE24B4A);
  static const Color kSurface     = Color(0xFFFFFFFF);
  static const Color kBg          = Color(0xFFF7F6F2);
  static const Color kText        = Color(0xFF2C2C2A);
  static const Color kText2       = Color(0xFF888780);
  static const Color kText3       = Color(0xFFB4B2A9);
  static const Color kBorderDef   = Color(0xFFD3D1C7);
  static const Color kGrayLight   = Color(0xFFF1EFE8);
  static const Color kGray        = Color(0xFF5F5E5A);

  static const Color kMapGradStart = Color(0xFFD4E8D4);
  static const Color kMapGradMid   = Color(0xFFB8D4B8);
  static const Color kMapGradEnd   = Color(0xFF9CBC9C);

  static const double kRadiusSm   = 8.0;
  static const double kRadiusMd   = 12.0;
  static const double kRadiusLg   = 16.0;
  static const double kRadiusPill = 100.0;

  static const double kPagePad    = 16.0;
  static const double kPagePadTop = 16.0;
  static const double kFieldGap   = 12.0;
  static const double kLabelGap   = 4.0;
  static const double kInlineGap  = 8.0;

  static const double kFontMicro   = 10.0;
  static const double kFontCaption = 11.0;
  static const double kFontSmall   = 12.0;
  static const double kFontBody    = 13.0;
  static const double kFontInput   = 14.0;

  static const double kMapImgHeight  = 130.0;
  static const double kMapCardRadius = 12.0;
  static const double kMapInfoPadH   = 14.0;
  static const double kMapInfoPadV   = 10.0;
  static const double kMapCardMB     = 14.0;

  static const List<BoxShadow> kCardShadow = [
    BoxShadow(
      color: Color(0x172C2C2A),
      blurRadius: 12,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> kDragBtnShadow = [
    BoxShadow(
      color: Color(0x172C2C2A),
      blurRadius: 12,
      offset: Offset(0, 2),
    ),
  ];

  // ── Received from Screen 3 ──────────────────────────────────────────────────
  late final BusinessIdentityModel _businessModel;

  // ── Map state ───────────────────────────────────────────────────────────────
  double _lat = 28.5759;
  double _lng = 77.3944;
  double _geocodeConfidence = 94.0;

  // ── Address controllers ─────────────────────────────────────────────────────
  final TextEditingController _addr1Ctrl =
      TextEditingController(text: '47 MG Road, Hazira');
  final TextEditingController _addr2Ctrl  = TextEditingController();
  final TextEditingController _cityCtrl   =
      TextEditingController(text: 'Gwalior');
  final TextEditingController _postalCtrl =
      TextEditingController(text: '474003');
  final TextEditingController _stateCtrl  =
      TextEditingController(text: 'Madhya Pradesh');

  // ── Validation ──────────────────────────────────────────────────────────────
  bool _submitted  = false;
  String? _addr1Error;
  String? _cityError;

  // ── Geocoding ───────────────────────────────────────────────────────────────
  bool _isGeocoding = false;
  Timer? _geocodeDebounce;

  // ── Entrance animation ──────────────────────────────────────────────────────
  late final AnimationController _entranceCtrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

  // ────────────────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();

    _businessModel = (Get.arguments is BusinessIdentityModel)
        ? Get.arguments as BusinessIdentityModel
        : BusinessIdentityModel(
            salonName: '',
            tagline: '',
            demographic: Demographic.unisex,
            atShop: true,
            homeService: false,
            homeRadiusKm: 25,
          );

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));

    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
    );
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
    );
    _entranceCtrl.forward();

    _addr1Ctrl.addListener(_onAddressChanged);
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _geocodeDebounce?.cancel();
    _addr1Ctrl.removeListener(_onAddressChanged);
    _addr1Ctrl.dispose();
    _addr2Ctrl.dispose();
    _cityCtrl.dispose();
    _postalCtrl.dispose();
    _stateCtrl.dispose();
    super.dispose();
  }

  // ── Geocoding debounce (stub — API call commented out) ─────────────────────

  void _onAddressChanged() {
    _geocodeDebounce?.cancel();
    _geocodeDebounce = Timer(const Duration(milliseconds: 500), () async {
      final address = _addr1Ctrl.text.trim();
      if (address.length < 5) return;
      setState(() => _isGeocoding = true);

      // ── API call — uncomment when backend / geocoding key is ready ─────────
      // final result = await GeocodingService.geocode(address);
      // setState(() {
      //   _lat = result.lat;
      //   _lng = result.lng;
      //   _geocodeConfidence = result.confidence;
      // });
      // ── End API block ───────────────────────────────────────────────────────

      setState(() => _isGeocoding = false);
    });
  }

  // ── Validation ──────────────────────────────────────────────────────────────

  void _validateAddr1() {
    setState(() {
      _addr1Error = _addr1Ctrl.text.trim().isEmpty
          ? 'Address line 1 is required'
          : null;
    });
  }

  void _validateCity() {
    setState(() {
      _cityError = _cityCtrl.text.trim().isEmpty ? 'City is required' : null;
    });
  }

  // ── Pin adjust handler ──────────────────────────────────────────────────────

  void _handleAdjustPin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configure Google Maps SDK to enable pin dragging'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── Next handler ─────────────────────────────────────────────────────────────

  void _handleNext() {
    setState(() => _submitted = true);
    _validateAddr1();
    _validateCity();

    if (_addr1Error != null || _cityError != null) return;

    // Persist location to SharedPrefs so ReviewScreen can read it when submitting.
    Get.find<OnboardingParser>().saveLocation(
      addressLine1: _addr1Ctrl.text.trim(),
      addressLine2: _addr2Ctrl.text.trim(),
      city:         _cityCtrl.text.trim(),
      postalCode:   _postalCtrl.text.trim(),
      state:        _stateCtrl.text.trim(),
      lat:          _lat,
      lng:          _lng,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '✓ Progress saved automatically',
          style: GoogleFonts.dmSans(fontSize: 11, color: Colors.white),
        ),
        backgroundColor: const Color(0xE02C2C2A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusPill),
        ),
        margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
        duration: const Duration(milliseconds: 2200),
        elevation: 0,
      ),
    );

    // Navigate to Screen 5 — Shop Images
    Get.toNamed(AppRouter.getShopImagesRoute());
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Build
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
                    padding: const EdgeInsets.fromLTRB(
                      kPagePad,
                      kPagePadTop,
                      kPagePad,
                      kPagePad,
                    ),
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

  // ─────────────────────────────────────────────────────────────────────────────
  // Step header — dot[0..3]=done, dot[4]=active, dot[5..8]=future
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildStepHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: kSurface,
        border: Border(
          bottom: BorderSide(color: kBorderDef, width: 1.0),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Progress dots ─────────────────────────────────────────────────
          Row(
            children: List.generate(9, (i) {
              final double w;
              final Color color;
              if (i < 4) {
                w = 16.0;
                color = kTealMid;
              } else if (i == 4) {
                w = 22.0;
                color = kBrand;
              } else {
                w = 7.0;
                color = kBorderDef;
              }
              return Padding(
                padding: EdgeInsets.only(right: i < 8 ? 5.0 : 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.ease,
                  width: w,
                  height: 5.0,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3.0),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Text(
            'STEP 4 OF 8 — LOCATION',
            style: GoogleFonts.dmSans(
              fontSize: kFontMicro,
              fontWeight: FontWeight.w600,
              color: kBrand,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Pin your shop on the map',
            style: GoogleFonts.dmSans(
              fontSize: 19.0,
              fontWeight: FontWeight.w700,
              color: kText,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Customers will use this to find and navigate to your salon',
            style: GoogleFonts.dmSans(
              fontSize: kFontSmall,
              fontWeight: FontWeight.w400,
              color: kText2,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Content
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildMapCard(),
        _buildGeocodeInfoBox(),
        _buildAddressLine1Field(),
        const SizedBox(height: kFieldGap),
        _buildAddressLine2Field(),
        const SizedBox(height: kFieldGap),
        _buildCityPostalRow(),
        const SizedBox(height: kFieldGap),
        _buildStateField(),
        const SizedBox(height: kFieldGap),
        _buildButtonRow(),
        const SizedBox(height: 16),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Map card
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildMapCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: kMapCardMB),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kMapCardRadius),
        border: Border.all(color: kBorderDef, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildMapImage(),
          _buildMapInfoBar(),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Map image area — static placeholder with gradient + grid + pin
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildMapImage() {
    return SizedBox(
      height: kMapImgHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kMapGradStart, kMapGradMid, kMapGradEnd],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // Layer 2: grid overlay at 12% opacity
          Opacity(
            opacity: 0.12,
            child: CustomPaint(
              painter: const _MapGridPainter(
                gridSize: 28.0,
                lineColor: kGray,
              ),
              child: const SizedBox.expand(),
            ),
          ),

          // Layer 3: map pin centered
          Center(
            child: CustomPaint(
              size: const Size(32, 40),
              painter: const _MapPinPainter(pinColor: kBrand),
            ),
          ),

          // Layer 4: "Drag to adjust" button — bottom-right
          Positioned(
            bottom: 8,
            right: 8,
            child: GestureDetector(
              onTap: _handleAdjustPin,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.circular(kRadiusSm),
                  boxShadow: kDragBtnShadow,
                ),
                child: Text(
                  'Drag to adjust',
                  style: GoogleFonts.dmSans(
                    fontSize: kFontCaption,
                    fontWeight: FontWeight.w600,
                    color: kBrand,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Map info bar — coordinates + confidence
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildMapInfoBar() {
    return Container(
      color: kSurface,
      padding: const EdgeInsets.symmetric(
        horizontal: kMapInfoPadH,
        vertical: kMapInfoPadV,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${_lat.toStringAsFixed(4)}°N, ${_lng.toStringAsFixed(4)}°E',
            style: GoogleFonts.dmSans(
              fontSize: kFontCaption,
              color: kText2,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '● ',
                style: TextStyle(
                  fontSize: kFontCaption,
                  fontWeight: FontWeight.w700,
                  color: kTeal,
                ),
              ),
              Text(
                '${_geocodeConfidence.round()}% accurate',
                style: GoogleFonts.dmSans(
                  fontSize: kFontCaption,
                  fontWeight: FontWeight.w600,
                  color: kTeal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Geocode info box — confidence-aware variant
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildGeocodeInfoBox() {
    final Color bgColor;
    final Color borderColor;
    final String boldText;
    final String bodyText;

    if (_geocodeConfidence >= 70) {
      bgColor     = kTealLight;
      borderColor = kTealMid;
      boldText    = 'Geocode confidence: ${_geocodeConfidence.round()}%';
      bodyText    = ' — Pin placed accurately. Customers within 50 km '
                    'will see your salon.';
    } else if (_geocodeConfidence >= 50) {
      bgColor     = kAmberLight;
      borderColor = kAmberMid;
      boldText    = 'Geocode confidence: ${_geocodeConfidence.round()}%';
      bodyText    = ' — Low confidence — please drag the pin to your '
                    'exact location.';
    } else {
      bgColor     = kRedLight;
      borderColor = kRedMid;
      boldText    = 'Geocode confidence: ${_geocodeConfidence.round()}%';
      bodyText    = ' — Could not place pin accurately. Please drag the '
                    'pin manually.';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: kFieldGap),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(kRadiusSm),
        border: Border(
          left: BorderSide(color: borderColor, width: 3),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: RichText(
        text: TextSpan(
          style: GoogleFonts.dmSans(
            fontSize: kFontSmall,
            color: kText2,
            height: 1.5,
          ),
          children: [
            TextSpan(
              text: boldText,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: kText,
              ),
            ),
            TextSpan(text: bodyText),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Shared helpers — label row + input field
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildLabelRow(String label, {bool required = false}) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: kFontMicro,
            fontWeight: FontWeight.w600,
            color: kText2,
            letterSpacing: 0.4,
          ),
        ),
        if (required) ...[
          const SizedBox(width: 3),
          Text(
            '*',
            style: GoogleFonts.dmSans(
              fontSize: kFontMicro,
              fontWeight: FontWeight.w600,
              color: kRedMid,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController ctrl,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.none,
    String? errorText,
    int? maxLength,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      maxLength: maxLength,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.dmSans(fontSize: kFontInput, color: kText3),
        filled: true,
        fillColor: kSurface,
        counterText: '',
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadiusSm),
          borderSide: BorderSide(
            color: errorText != null ? kRedMid : kBorderDef,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadiusSm),
          borderSide: const BorderSide(color: kBrand, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadiusSm),
          borderSide: const BorderSide(color: kRedMid, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadiusSm),
          borderSide: const BorderSide(color: kRedMid, width: 1.5),
        ),
      ),
      style: GoogleFonts.dmSans(fontSize: kFontInput, color: kText),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Address line 1
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildAddressLine1Field() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelRow('ADDRESS LINE 1', required: true),
        const SizedBox(height: kLabelGap),
        _buildInputField(
          ctrl: _addr1Ctrl,
          hint: 'e.g. 47 MG Road, Sector 5',
          keyboardType: TextInputType.streetAddress,
          capitalization: TextCapitalization.words,
          errorText: _addr1Error,
        ),
        if (_addr1Error != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              _addr1Error!,
              style: GoogleFonts.dmSans(
                fontSize: kFontCaption,
                color: kRedMid,
              ),
            ),
          ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Address line 2
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildAddressLine2Field() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelRow('ADDRESS LINE 2 (OPTIONAL)'),
        const SizedBox(height: kLabelGap),
        _buildInputField(
          ctrl: _addr2Ctrl,
          hint: 'Floor, landmark, shop no.',
          keyboardType: TextInputType.streetAddress,
          capitalization: TextCapitalization.words,
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // City + Postal row
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildCityPostalRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildCityField()),
        const SizedBox(width: kInlineGap),
        Expanded(child: _buildPostalField()),
      ],
    );
  }

  Widget _buildCityField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelRow('CITY', required: true),
        const SizedBox(height: kLabelGap),
        _buildInputField(
          ctrl: _cityCtrl,
          hint: 'e.g. Gwalior',
          keyboardType: TextInputType.text,
          capitalization: TextCapitalization.words,
          errorText: _cityError,
        ),
        if (_cityError != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              _cityError!,
              style: GoogleFonts.dmSans(
                fontSize: kFontCaption,
                color: kRedMid,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPostalField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelRow('POSTAL CODE'),
        const SizedBox(height: kLabelGap),
        _buildInputField(
          ctrl: _postalCtrl,
          hint: '000000',
          keyboardType: TextInputType.number,
          maxLength: 6,
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // State field
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildStateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelRow('STATE'),
        const SizedBox(height: kLabelGap),
        _buildInputField(
          ctrl: _stateCtrl,
          hint: 'e.g. Madhya Pradesh',
          keyboardType: TextInputType.text,
          capitalization: TextCapitalization.words,
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Button row
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildButtonRow() {
    return Row(
      children: [
        Expanded(child: _buildBackButton()),
        const SizedBox(width: kInlineGap),
        Expanded(child: _buildNextButton()),
      ],
    );
  }

  Widget _buildBackButton() {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: () => Get.back(),
        style: OutlinedButton.styleFrom(
          foregroundColor: kText,
          backgroundColor: Colors.transparent,
          side: const BorderSide(color: kBorderDef, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadiusMd),
          ),
          padding: EdgeInsets.zero,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.pressed) ? kGrayLight : null,
          ),
        ),
        child: Text(
          '← Back',
          style: GoogleFonts.dmSans(
            fontSize: kFontInput,
            fontWeight: FontWeight.w600,
            color: kText,
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: _handleNext,
        style: ElevatedButton.styleFrom(
          backgroundColor: kBrand,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadiusMd),
          ),
          padding: EdgeInsets.zero,
          animationDuration: const Duration(milliseconds: 150),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.pressed) ? kBrandDark : null,
          ),
        ),
        child: Text(
          'Next →',
          style: GoogleFonts.dmSans(
            fontSize: kFontInput,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }
}

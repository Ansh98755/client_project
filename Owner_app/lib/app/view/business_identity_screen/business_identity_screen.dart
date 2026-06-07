// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:owner/app/backend/parse/onboarding_parse.dart';
import 'package:owner/app/helper/router.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Enums & Models
// ─────────────────────────────────────────────────────────────────────────────

enum Demographic { men, women, unisex }

class BusinessIdentityModel {
  final String salonName;
  final String tagline;
  final Demographic demographic;
  final bool atShop;
  final bool homeService;
  final int homeRadiusKm;

  const BusinessIdentityModel({
    required this.salonName,
    required this.tagline,
    required this.demographic,
    required this.atShop,
    required this.homeService,
    required this.homeRadiusKm,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Screen — Step 3: Business Identity
// Route: /onboarding/business-identity
// ─────────────────────────────────────────────────────────────────────────────

class BusinessIdentityScreen extends StatefulWidget {
  const BusinessIdentityScreen({super.key});

  @override
  State<BusinessIdentityScreen> createState() => _BusinessIdentityScreenState();
}

class _BusinessIdentityScreenState extends State<BusinessIdentityScreen>
    with SingleTickerProviderStateMixin {
  // ── Design tokens ───────────────────────────────────────────────────────────
  static const Color kBrand      = Color(0xFF534AB7);
  static const Color kBrandDark  = Color(0xFF26215C);
  static const Color kBrandLight = Color(0xFFEEEDFE);
  static const Color kBrandMid   = Color(0xFF7F77DD);
  static const Color kTealMid    = Color(0xFF1D9E75);
  static const Color kRedMid     = Color(0xFFE24B4A);
  static const Color kSurface    = Color(0xFFFFFFFF);
  static const Color kBg         = Color(0xFFF7F6F2);
  static const Color kText       = Color(0xFF2C2C2A);
  static const Color kText2      = Color(0xFF888780);
  static const Color kText3      = Color(0xFFB4B2A9);
  static const Color kBorderDef  = Color(0xFFD3D1C7);
  static const Color kGrayLight  = Color(0xFFF1EFE8);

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

  // ── Controllers ─────────────────────────────────────────────────────────────
  final TextEditingController _salonNameCtrl =
      TextEditingController(text: 'The Fade Studio');
  final TextEditingController _taglineCtrl = TextEditingController();

  // ── State ───────────────────────────────────────────────────────────────────
  Demographic _demographic = Demographic.men;
  bool _atShop      = true;
  bool _homeService = false;
  double _radiusKm  = 25.0;

  // ── Validation ──────────────────────────────────────────────────────────────
  bool _submitted  = false;
  String? _nameError;

  // ── Entrance animation ──────────────────────────────────────────────────────
  late final AnimationController _entranceCtrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

  // ────────────────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();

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
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _salonNameCtrl.dispose();
    _taglineCtrl.dispose();
    super.dispose();
  }

  // ── Validation ──────────────────────────────────────────────────────────────

  void _validateName() {
    setState(() {
      _nameError = _salonNameCtrl.text.trim().isEmpty
          ? 'Salon name is required'
          : _salonNameCtrl.text.trim().length > 100
              ? 'Maximum 100 characters'
              : null;
    });
  }

  // ── Continue handler ─────────────────────────────────────────────────────────

  void _handleNext() {
    setState(() => _submitted = true);
    _validateName();

    if (_nameError != null) return;

    // Persist to SharedPrefs so ReviewScreen can read it when submitting.
    Get.find<OnboardingParser>().saveSalonIdentity(
      name:          _salonNameCtrl.text.trim(),
      tagline:       _taglineCtrl.text.trim(),
      demographic:   _demographic.name, // 'men' | 'women' | 'unisex'
      atShop:        _atShop,
      homeService:   _homeService,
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

    // Navigate to Screen 4 — Location & Map
    // Pass BusinessIdentityModel as argument (location screen uses it for fallback display).
    Get.toNamed(
      AppRouter.getLocationMapRoute(),
      arguments: BusinessIdentityModel(
        salonName:    _salonNameCtrl.text.trim(),
        tagline:      _taglineCtrl.text.trim(),
        demographic:  _demographic,
        atShop:       _atShop,
        homeService:  _homeService,
        homeRadiusKm: _radiusKm.round(),
      ),
    );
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
  // Step header — dot[0,1,2]=done, dot[3]=active, dot[4..8]=future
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
              if (i < 3) {
                w = 16.0;
                color = kTealMid;
              } else if (i == 3) {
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
            'STEP 3 OF 8 — BUSINESS',
            style: GoogleFonts.dmSans(
              fontSize: kFontMicro,
              fontWeight: FontWeight.w600,
              color: kBrand,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Your salon identity',
            style: GoogleFonts.dmSans(
              fontSize: 19.0,
              fontWeight: FontWeight.w700,
              color: kText,
              height: 1.2,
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
        _buildSalonNameField(),
        const SizedBox(height: kFieldGap),
        _buildTaglineField(),
        const SizedBox(height: kFieldGap),
        _buildDemographicField(),
        const SizedBox(height: kFieldGap),
        _buildServiceLocationsLabel(),
        const SizedBox(height: kFieldGap),
        _buildLocationsCard(),
        _buildRadiusSlider(),
        const SizedBox(height: kFieldGap),
        _buildButtonRow(),
        const SizedBox(height: 16),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Salon name field
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildSalonNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'SALON NAME',
              style: GoogleFonts.dmSans(
                fontSize: kFontMicro,
                fontWeight: FontWeight.w600,
                color: kText2,
                letterSpacing: 0.4,
              ),
            ),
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
        ),
        const SizedBox(height: kLabelGap),
        TextFormField(
          controller: _salonNameCtrl,
          keyboardType: TextInputType.text,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) {
            if (_submitted) _validateName();
          },
          decoration: InputDecoration(
            hintText: 'e.g. The Fade Studio',
            hintStyle: GoogleFonts.dmSans(fontSize: kFontInput, color: kText3),
            filled: true,
            fillColor: kSurface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(kRadiusSm),
              borderSide: BorderSide(
                color: _nameError != null ? kRedMid : kBorderDef,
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
        ),
        if (_nameError != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              _nameError!,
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
  // Tagline field
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildTaglineField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TAGLINE (OPTIONAL)',
          style: GoogleFonts.dmSans(
            fontSize: kFontMicro,
            fontWeight: FontWeight.w600,
            color: kText2,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: kLabelGap),
        TextFormField(
          controller: _taglineCtrl,
          keyboardType: TextInputType.text,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'e.g. Precision cuts, premium care',
            hintStyle: GoogleFonts.dmSans(fontSize: kFontInput, color: kText3),
            filled: true,
            fillColor: kSurface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(kRadiusSm),
              borderSide: const BorderSide(color: kBorderDef, width: 1.5),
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
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Demographic chip row
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildDemographicField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'TARGET DEMOGRAPHIC',
              style: GoogleFonts.dmSans(
                fontSize: kFontMicro,
                fontWeight: FontWeight.w600,
                color: kText2,
                letterSpacing: 0.4,
              ),
            ),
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
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 0,
          runSpacing: 0,
          children: [
            _buildDemoChip(Demographic.men, 'Men'),
            _buildDemoChip(Demographic.women, 'Women'),
            _buildDemoChip(Demographic.unisex, 'Unisex'),
          ],
        ),
      ],
    );
  }

  Widget _buildDemoChip(Demographic demo, String label) {
    final bool isOn = _demographic == demo;
    return GestureDetector(
      onTap: () => setState(() => _demographic = demo),
      child: Container(
        margin: const EdgeInsets.all(3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isOn ? kBrandLight : Colors.transparent,
          border: Border.all(
            color: isOn ? kBrandMid : kBorderDef,
            width: 1.0,
          ),
          borderRadius: BorderRadius.circular(kRadiusPill),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: kFontSmall,
            fontWeight: isOn ? FontWeight.w500 : FontWeight.w400,
            color: isOn ? kBrandDark : kText2,
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Service locations label
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildServiceLocationsLabel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SERVICE LOCATIONS',
          style: GoogleFonts.dmSans(
            fontSize: kFontMicro,
            fontWeight: FontWeight.w600,
            color: kText2,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Service locations card
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildLocationsCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: kFieldGap),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(kRadiusLg),
        border: Border.all(color: kBorderDef, width: 1.0),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _buildToggleRow(
            title: 'At shop',
            subtitle: 'Physical location',
            value: _atShop,
            onChanged: (v) => setState(() => _atShop = v),
            hasBorderBottom: true,
          ),
          _buildToggleRow(
            title: 'Home service',
            subtitle: 'Travel to customer',
            value: _homeService,
            onChanged: (v) => setState(() => _homeService = v),
            hasBorderBottom: false,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool hasBorderBottom,
  }) {
    return Container(
      decoration: hasBorderBottom
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: kBorderDef, width: 1.0),
              ),
            )
          : null,
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.dmSans(
                  fontSize: kFontBody,
                  fontWeight: FontWeight.w600,
                  color: kText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.dmSans(
                  fontSize: kFontCaption,
                  color: kText2,
                ),
              ),
            ],
          ),
          _buildToggleSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _buildToggleSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.ease,
        width: 40,
        height: 22,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          color: value ? kTealMid : kBorderDef,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.ease,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Radius slider — only visible when _homeService == true
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildRadiusSlider() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: _homeService
          ? Padding(
              padding: const EdgeInsets.only(bottom: kFieldGap),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SERVICE RADIUS (HOME SERVICE)',
                    style: GoogleFonts.dmSans(
                      fontSize: kFontMicro,
                      fontWeight: FontWeight.w600,
                      color: kText2,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4.0,
                      activeTrackColor: kBrand,
                      inactiveTrackColor: kBorderDef,
                      thumbColor: kBrand,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 9.0,
                      ),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 14),
                      overlayColor: Color(0x26534AB7),
                      trackShape: const RoundedRectSliderTrackShape(),
                    ),
                    child: Slider(
                      value: _radiusKm,
                      min: 1.0,
                      max: 100.0,
                      divisions: 99,
                      onChanged: (v) => setState(() => _radiusKm = v),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '1 km',
                          style: GoogleFonts.dmSans(
                            fontSize: kFontMicro,
                            color: kText3,
                          ),
                        ),
                        Text(
                          '100 km',
                          style: GoogleFonts.dmSans(
                            fontSize: kFontMicro,
                            color: kText3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${_radiusKm.round()} km selected',
                        style: GoogleFonts.dmSans(
                          fontSize: kFontCaption,
                          fontWeight: FontWeight.w600,
                          color: kBrand,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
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
            (states) => states.contains(WidgetState.pressed) ? kGrayLight : null,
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

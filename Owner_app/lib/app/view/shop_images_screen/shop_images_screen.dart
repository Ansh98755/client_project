// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:owner/app/helper/router.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Model
// ─────────────────────────────────────────────────────────────────────────────

class ShopImage {
  final int index;
  final XFile? file;
  const ShopImage({required this.index, this.file});
  bool get isEmpty => file == null;
  bool get isCover => index == 0;
}

// ─────────────────────────────────────────────────────────────────────────────
// Screen 5 — Shop Images  (Step 5 of 8)
// ─────────────────────────────────────────────────────────────────────────────

class ShopImagesScreen extends StatefulWidget {
  const ShopImagesScreen({super.key});

  @override
  State<ShopImagesScreen> createState() => _ShopImagesScreenState();
}

class _ShopImagesScreenState extends State<ShopImagesScreen>
    with SingleTickerProviderStateMixin {
  // ── Tokens ──────────────────────────────────────────────────────────────────
  static const Color kBrand      = Color(0xFF534AB7);
  static const Color kBrandLight = Color(0xFFEEEDFE);
  static const Color kTealMid    = Color(0xFF1D9E75);
  static const Color kSurface    = Color(0xFFFFFFFF);
  static const Color kBg         = Color(0xFFF7F6F2);
  static const Color kText       = Color(0xFF2C2C2A);
  static const Color kText2      = Color(0xFF888780);
  static const Color kText3      = Color(0xFFB4B2A9);
  static const Color kBorderDef  = Color(0xFFD3D1C7);
  static const Color kGrayLight  = Color(0xFFF1EFE8);
  static const Color kGray       = Color(0xFF5F5E5A);
  static const double kRadiusSm  = 8.0;
  static const double kRadiusMd  = 12.0;
  static const double kRadiusPill= 100.0;
  static const double kPagePad   = 16.0;
  static const double kFieldGap  = 12.0;

  // ── State ───────────────────────────────────────────────────────────────────
  final List<ShopImage> _slots = List.generate(8, (i) => ShopImage(index: i));
  final ImagePicker _picker = ImagePicker();

  late final AnimationController _entranceCtrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

  int get _filledCount => _slots.where((s) => !s.isEmpty).length;

  @override
  void initState() {
    super.initState();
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

  Future<void> _pickImage(int index) async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 1920);
    if (file != null) {
      setState(() => _slots[index] = ShopImage(index: index, file: file));
    }
  }

  void _deleteImage(int index) {
    if (index == 0) return;
    setState(() => _slots[index] = ShopImage(index: index));
  }

  void _handleNext() {
    if (_slots[0].isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please add a cover photo before continuing',
              style: GoogleFonts.dmSans(fontSize: 11, color: Colors.white)),
          backgroundColor: const Color(0xE02C2C2A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusPill)),
          margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
          duration: const Duration(milliseconds: 2200),
          elevation: 0,
        ),
      );
      return;
    }
    // Pass only the XFile objects (non-null) so OperatingHoursScreen can
    // thread them through to ReviewScreen for upload at submit time.
    final photos = _slots
        .where((s) => !s.isEmpty)
        .map((s) => s.file!)
        .toList();
    Get.toNamed(AppRouter.getOperatingHoursRoute(), arguments: photos);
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
              final double w = i < 5 ? 16.0 : (i == 5 ? 22.0 : 7.0);
              final Color c = i < 5 ? kTealMid : (i == 5 ? kBrand : kBorderDef);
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
          Text('STEP 5 OF 8 — SHOP PHOTOS',
              style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w600, color: kBrand, letterSpacing: 0.5)),
          const SizedBox(height: 3),
          Text('Upload shop images',
              style: GoogleFonts.dmSans(fontSize: 19, fontWeight: FontWeight.w700, color: kText, height: 1.2)),
          const SizedBox(height: 3),
          Text('Show customers what makes your space special',
              style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w400, color: kText2, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Info box
        Container(
          margin: const EdgeInsets.only(bottom: kFieldGap),
          decoration: BoxDecoration(
            color: kBrandLight,
            borderRadius: BorderRadius.circular(kRadiusSm),
            border: const Border(left: BorderSide(color: kBrand, width: 3)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.dmSans(fontSize: 12, color: kText2, height: 1.5),
              children: [
                TextSpan(text: 'Cover photo is mandatory.', style: const TextStyle(fontWeight: FontWeight.w600, color: kText)),
                const TextSpan(text: ' Upload 1–8 photos (JPG/PNG/WEBP, max 5 MB, min 800×600 px). Drag to reorder. First slot is always your cover.'),
              ],
            ),
          ),
        ),

        // Image grid
        GridView.count(
          crossAxisCount: 4,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: List.generate(8, (i) => _buildSlot(i)),
        ),
        const SizedBox(height: 8),

        // Upload hint
        Wrap(
          children: [
            Text('$_filledCount of 8 photos uploaded',
                style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: kBrand)),
            Text(' · Tap + to add more · Drag slots to reorder · Cover cannot be deleted',
                style: GoogleFonts.dmSans(fontSize: 11, color: kText2, height: 1.4)),
          ],
        ),
        const SizedBox(height: 14),

        // Format hint bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(color: kGrayLight, borderRadius: BorderRadius.circular(kRadiusSm)),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 14, color: kGray),
              const SizedBox(width: 8),
              Text('Format: JPG, PNG, WEBP · Max 5 MB · Min 800×600 px',
                  style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
            ],
          ),
        ),
        const SizedBox(height: 14),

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
                ),
                child: Text('Next: Hours →', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            )),
          ],
        ),
        const SizedBox(height: 4),

        // Skip button
        TextButton(
          onPressed: () => Get.toNamed(AppRouter.getOperatingHoursRoute(), arguments: <XFile>[]),
          child: Text('Skip for now (add photos later)',
              style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w400, color: kText2)),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSlot(int i) {
    final slot = _slots[i];
    final isCover = i == 0;

    return GestureDetector(
      onTap: () => _pickImage(i),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kRadiusSm),
        child: Container(
          decoration: BoxDecoration(
            color: slot.isEmpty
                ? (isCover ? kBrandLight : kGrayLight)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(kRadiusSm),
            border: Border.all(
              color: slot.isEmpty
                  ? (isCover ? kBrand : kBorderDef)
                  : Colors.transparent,
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: slot.isEmpty
              ? _buildEmptySlot(isCover)
              : _buildFilledSlot(slot),
        ),
      ),
    );
  }

  Widget _buildEmptySlot(bool isCover) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('+', style: GoogleFonts.dmSans(fontSize: 18, color: isCover ? kBrand : kText3, fontWeight: FontWeight.w400)),
        Text('Add photo', style: GoogleFonts.dmSans(fontSize: 9, color: isCover ? kBrand : kText3, fontWeight: isCover ? FontWeight.w600 : FontWeight.w400)),
      ],
    );
  }

  Widget _buildFilledSlot(ShopImage slot) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Image
        slot.file != null
            ? Image.file(File(slot.file!.path), fit: BoxFit.cover)
            : Container(color: kBrandLight),

        // Cover label strip
        if (slot.isCover)
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              height: 16,
              color: kBrand,
              alignment: Alignment.center,
              child: Text('COVER',
                  style: GoogleFonts.dmSans(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.6)),
            ),
          ),

        // Delete button (not on cover)
        if (!slot.isCover)
          Positioned(
            top: 3, right: 3,
            child: GestureDetector(
              onTap: () => _deleteImage(slot.index),
              child: Container(
                width: 17, height: 17,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x85000000),
                ),
                child: const Center(
                  child: Text('×', style: TextStyle(color: Colors.white, fontSize: 10, height: 1.0)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

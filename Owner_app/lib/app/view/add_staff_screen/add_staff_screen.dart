// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
// ─────────────────────────────────────────────────────────────────────────────
// Screen 12 — Add Staff + PIN Modal  (/owner/staff/add)
// ─────────────────────────────────────────────────────────────────────────────

enum CompType { commission, salary }

class AddStaffScreen extends StatefulWidget {
  const AddStaffScreen({super.key});

  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen>
    with SingleTickerProviderStateMixin {
  // ── Tokens ──────────────────────────────────────────────────────────────────
  static const Color kBrand      = Color(0xFF534AB7);
  static const Color kBrandDark  = Color(0xFF26215C);
  static const Color kBrandLight = Color(0xFFEEEDFE);
  static const Color kTealMid    = Color(0xFF1D9E75);
  static const Color kAmber      = Color(0xFF854F0B);
  static const Color kRedMid     = Color(0xFFE24B4A);
  static const Color kSurface    = Color(0xFFFFFFFF);
  static const Color kBg         = Color(0xFFF7F6F2);
  static const Color kText       = Color(0xFF2C2C2A);
  static const Color kText2      = Color(0xFF888780);
  static const Color kText3      = Color(0xFFB4B2A9);
  static const Color kBorderDef  = Color(0xFFD3D1C7);
  static const Color kGrayLight  = Color(0xFFF1EFE8);
  static const double kRadiusSm  = 8.0;
  static const double kRadiusMd  = 12.0;
  static const double kRadiusPill= 100.0;
  static const double kPagePad   = 16.0;
  static const double kFieldGap  = 12.0;
  static const double kLabelGap  = 4.0;

  // ── Controllers ─────────────────────────────────────────────────────────────
  final TextEditingController _firstCtrl    = TextEditingController();
  final TextEditingController _lastCtrl     = TextEditingController();
  final TextEditingController _mobileCtrl   = TextEditingController();
  final TextEditingController _commRateCtrl = TextEditingController(text: '20');
  final TextEditingController _salaryCtrl   = TextEditingController();

  // ── State ───────────────────────────────────────────────────────────────────
  String _counter   = 'Counter 1';
  final Set<String> _categories = {'Hair', 'Beard'};
  CompType _compType   = CompType.commission;
  String _salaryCycle  = 'Monthly';
  bool _isActive       = true;
  bool _showPinModal   = false;
  String _generatedPin = '';
  bool _pinRevealed    = false;
  bool _isSaving       = false;
  bool _copied         = false;

  // ── Validation ──────────────────────────────────────────────────────────────
  bool _submitted      = false;
  String? _firstError;
  String? _lastError;
  String? _mobileError;
  String? _categoryError;
  String? _commRateError;
  String? _salaryError;

  Timer? _copyResetTimer;

  late final AnimationController _entranceCtrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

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
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _mobileCtrl.dispose();
    _commRateCtrl.dispose();
    _salaryCtrl.dispose();
    _copyResetTimer?.cancel();
    super.dispose();
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  String _generatePin() {
    final pin = Random().nextInt(900000) + 100000;
    return pin.toString();
  }

  bool _validate() {
    bool ok = true;
    setState(() {
      _firstError    = _firstCtrl.text.trim().isEmpty ? 'First name is required' : null;
      _lastError     = _lastCtrl.text.trim().isEmpty  ? 'Last name is required'  : null;
      _mobileError   = _mobileCtrl.text.trim().isEmpty ? 'Mobile number is required' : null;
      _categoryError = _categories.isEmpty ? 'Select at least one category' : null;
      if (_compType == CompType.commission) {
        _commRateError = _commRateCtrl.text.trim().isEmpty ? 'Commission rate is required' : null;
        _salaryError   = null;
      } else {
        _salaryError   = _salaryCtrl.text.trim().isEmpty ? 'Salary amount is required' : null;
        _commRateError = null;
      }
      if (_firstError != null || _lastError != null || _mobileError != null ||
          _categoryError != null || _commRateError != null || _salaryError != null) { ok = false; }
    });
    return ok;
  }

  Future<void> _handleSave() async {
    setState(() => _submitted = true);
    if (!_validate()) return;

    setState(() => _isSaving = true);
    await Future.delayed(const Duration(seconds: 1));

    final pin = _generatePin();
    setState(() {
      _isSaving      = false;
      _generatedPin  = pin;
      _showPinModal  = true;
      _pinRevealed   = false;
    });

    // Reveal PIN after 1200ms
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _pinRevealed = true);
    });
  }

  void _closePinModal() {
    setState(() => _showPinModal = false);
    Get.back();
  }

  void _copyPin() async {
    await Clipboard.setData(ClipboardData(text: _generatedPin));
    setState(() => _copied = true);
    _copyResetTimer?.cancel();
    _copyResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  String get _formattedPin => _generatedPin.split('').join(' ');

  // ─────────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Main screen ────────────────────────────────────────────────────
            FadeTransition(
              opacity: _opacityAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(),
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

            // ── PIN modal overlay ──────────────────────────────────────────────
            if (_showPinModal) _buildPinModalOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      decoration: const BoxDecoration(
        color: kSurface,
        border: Border(bottom: BorderSide(color: kBorderDef, width: 1.0)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(shape: BoxShape.circle, color: kGrayLight),
              child: Center(child: Text('←', style: GoogleFonts.dmSans(fontSize: 14, color: kText2))),
            ),
          ),
          const SizedBox(width: 12),
          Text('Add Staff Member', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // First name
        _buildField(
          label: 'FIRST NAME', required: true,
          ctrl: _firstCtrl, hint: 'e.g. Ravi',
          errorText: _firstError,
          onChanged: (_) { if (_submitted) _validate(); },
        ),
        const SizedBox(height: kFieldGap),

        // Last name
        _buildField(
          label: 'LAST NAME', required: true,
          ctrl: _lastCtrl, hint: 'e.g. Kumar',
          errorText: _lastError,
          onChanged: (_) { if (_submitted) _validate(); },
        ),
        const SizedBox(height: kFieldGap),

        // Mobile
        _buildField(
          label: 'MOBILE NUMBER', required: true,
          ctrl: _mobileCtrl, hint: '+91 9876543210',
          keyboardType: TextInputType.phone,
          errorText: _mobileError,
          onChanged: (_) { if (_submitted) _validate(); },
        ),
        const SizedBox(height: kFieldGap),

        // Counter dropdown
        _buildLabel('ASSIGNED COUNTER', required: true),
        const SizedBox(height: kLabelGap),
        DropdownButtonFormField<String>(
          value: _counter,
          items: ['Counter 1', 'Counter 2', 'Counter 3']
              .map((c) => DropdownMenuItem(value: c, child: Text(c, style: GoogleFonts.dmSans(fontSize: 14, color: kText))))
              .toList(),
          onChanged: (v) => setState(() => _counter = v!),
          decoration: _inputDecoration(hint: '', errorText: null),
          style: GoogleFonts.dmSans(fontSize: 14, color: kText),
          dropdownColor: kSurface,
        ),
        const SizedBox(height: kFieldGap),

        // Service categories
        _buildLabel('SERVICE CATEGORIES', required: true),
        const SizedBox(height: 6),
        Wrap(
          spacing: 0, runSpacing: 0,
          children: ['Hair', 'Beard', 'Skin', 'Nails'].map((cat) {
            final isOn = _categories.contains(cat);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isOn) { _categories.remove(cat); } else { _categories.add(cat); }
                  if (_submitted) { _validate(); }
                });
              },
              child: Container(
                margin: const EdgeInsets.all(3),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: isOn ? kBrandLight : Colors.transparent,
                  border: Border.all(color: isOn ? const Color(0xFF7F77DD) : kBorderDef, width: 1.0),
                  borderRadius: BorderRadius.circular(kRadiusPill),
                ),
                child: Text(cat, style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: isOn ? FontWeight.w500 : FontWeight.w400,
                  color: isOn ? kBrandDark : kText2,
                )),
              ),
            );
          }).toList(),
        ),
        if (_categoryError != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(_categoryError!, style: GoogleFonts.dmSans(fontSize: 11, color: kRedMid)),
          ),
        const SizedBox(height: kFieldGap),

        // Compensation type toggle
        _buildLabel('COMPENSATION TYPE', required: true),
        const SizedBox(height: 6),
        _buildCompToggle(),
        const SizedBox(height: kFieldGap),

        // Commission fields
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: _compType == CompType.commission
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildField(
                      label: 'COMMISSION RATE (%)', required: true,
                      ctrl: _commRateCtrl, hint: '20',
                      keyboardType: TextInputType.number,
                      errorText: _commRateError,
                      onChanged: (_) { if (_submitted) _validate(); },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Staff earns ${_commRateCtrl.text.isEmpty ? '0' : _commRateCtrl.text}% of each completed appointment\'s gross revenue',
                      style: GoogleFonts.dmSans(fontSize: 11, color: kText2),
                    ),
                    const SizedBox(height: kFieldGap),
                  ],
                )
              : const SizedBox.shrink(),
        ),

        // Salary fields
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: _compType == CompType.salary
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildField(
                      label: 'MONTHLY SALARY AMOUNT', required: true,
                      ctrl: _salaryCtrl, hint: 'e.g. 18000',
                      keyboardType: TextInputType.number,
                      errorText: _salaryError,
                      onChanged: (_) { if (_submitted) _validate(); },
                    ),
                    const SizedBox(height: kFieldGap),
                    _buildLabel('SALARY CYCLE', required: false),
                    const SizedBox(height: kLabelGap),
                    DropdownButtonFormField<String>(
                      value: _salaryCycle,
                      items: ['Monthly', 'Bi-weekly', 'Weekly']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c, style: GoogleFonts.dmSans(fontSize: 14, color: kText))))
                          .toList(),
                      onChanged: (v) => setState(() => _salaryCycle = v!),
                      decoration: _inputDecoration(hint: '', errorText: null),
                      style: GoogleFonts.dmSans(fontSize: 14, color: kText),
                      dropdownColor: kSurface,
                    ),
                    const SizedBox(height: kFieldGap),
                    Container(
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
                            const TextSpan(text: 'Salary is stored for your payroll reference only. It is '),
                            TextSpan(text: 'not auto-deducted', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2C2C2A))),
                            const TextSpan(text: ' from the wallet.'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: kFieldGap),
                  ],
                )
              : const SizedBox.shrink(),
        ),

        // Active toggle
        Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: kBorderDef, width: 1.0)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 11),
          margin: const EdgeInsets.only(top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Account active', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w500, color: kText)),
                  Text('Inactive staff cannot log into the stylist app',
                      style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
                ],
              ),
              _buildToggle(value: _isActive, onChanged: (v) => setState(() => _isActive = v)),
            ],
          ),
        ),

        // PIN info box
        Container(
          margin: const EdgeInsets.only(top: 12, bottom: kFieldGap),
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
                TextSpan(text: 'Login PIN will be auto-generated', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2C2C2A))),
                const TextSpan(text: ' on save — a unique 6-digit PIN is shown once. Share it with your staff member. They log in using mobile + PIN.'),
              ],
            ),
          ),
        ),

        // Save button
        SizedBox(
          width: double.infinity, height: 48,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: kBrand, foregroundColor: Colors.white, elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
            ),
            child: _isSaving
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('Save & Generate PIN',
                    style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ── Comp toggle ──────────────────────────────────────────────────────────────

  Widget _buildCompToggle() {
    return Row(
      children: [
        Expanded(child: _buildCompOption(
          type: CompType.commission,
          symbol: '%',
          label: 'Commission',
          sub: '% of revenue earned',
        )),
        const SizedBox(width: 8),
        Expanded(child: _buildCompOption(
          type: CompType.salary,
          symbol: '₹',
          label: 'Fixed Salary',
          sub: 'Monthly fixed amount',
        )),
      ],
    );
  }

  Widget _buildCompOption({
    required CompType type,
    required String symbol,
    required String label,
    required String sub,
  }) {
    final isOn = _compType == type;
    return GestureDetector(
      onTap: () => setState(() => _compType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.ease,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: isOn ? kBrandLight : kSurface,
          border: Border.all(color: isOn ? kBrand : kBorderDef, width: 1.5),
          borderRadius: BorderRadius.circular(kRadiusMd),
        ),
        child: Column(
          children: [
            Text(symbol, style: GoogleFonts.dmSans(fontSize: 22, color: isOn ? kBrand : kText2)),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700,
                color: isOn ? kBrandDark : kText)),
            const SizedBox(height: 2),
            Text(sub, style: GoogleFonts.dmSans(fontSize: 10, color: isOn ? kBrand : kText2),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // ── PIN modal ────────────────────────────────────────────────────────────────

  Widget _buildPinModalOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () {}, // absorb taps on backdrop
        child: Container(
          color: const Color(0xB2161413),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('🔐 PIN Generated!',
                        style: GoogleFonts.dmSans(fontSize: 17, fontWeight: FontWeight.w700, color: kText)),
                    const SizedBox(height: 4),
                    Text('Share this PIN with your staff member. They will use it along with their mobile number to log in to the stylist app.',
                        style: GoogleFonts.dmSans(fontSize: 12, color: kText2, height: 1.4)),
                    const SizedBox(height: 20),

                    // PIN display
                    Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: kBrandLight,
                        borderRadius: BorderRadius.circular(kRadiusMd),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        child: Text(
                          key: ValueKey(_pinRevealed),
                          _pinRevealed ? _formattedPin : '· · · · · ·',
                          style: GoogleFonts.dmMono(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            color: kBrandDark,
                            letterSpacing: 0.15,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                    Text('⚠️ This PIN is shown only once. Copy and share it securely.',
                        style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: kAmber),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),

                    // Copy button
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _pinRevealed ? _copyPin : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kBrand, foregroundColor: Colors.white, elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
                        ),
                        child: Text(
                          _copied ? '✓ Copied!' : 'Copy PIN — $_generatedPin',
                          style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Done button
                    SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: _closePinModal,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kText,
                          side: const BorderSide(color: kBorderDef, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
                        ),
                        child: Text('Done → Back to Staff List',
                            style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: kText)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Shared widgets ───────────────────────────────────────────────────────────

  Widget _buildLabel(String label, {required bool required}) {
    return Row(
      children: [
        Text(label, style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w600, color: kText2, letterSpacing: 0.4)),
        if (required) ...[
          const SizedBox(width: 3),
          Text('*', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w600, color: kRedMid)),
        ],
      ],
    );
  }

  Widget _buildField({
    required String label,
    required bool required,
    required TextEditingController ctrl,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.words,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        const SizedBox(height: kLabelGap),
        TextFormField(
          controller: ctrl,
          keyboardType: keyboardType,
          textCapitalization: capitalization,
          onChanged: onChanged,
          decoration: _inputDecoration(hint: hint, errorText: errorText),
          style: GoogleFonts.dmSans(fontSize: 14, color: kText),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(errorText, style: GoogleFonts.dmSans(fontSize: 11, color: kRedMid)),
          ),
      ],
    );
  }

  InputDecoration _inputDecoration({String? hint, String? errorText}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.dmSans(fontSize: 14, color: kText3),
      filled: true,
      fillColor: kSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kRadiusSm),
        borderSide: BorderSide(color: errorText != null ? kRedMid : kBorderDef, width: 1.5),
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
    );
  }

  Widget _buildToggle({required bool value, required ValueChanged<bool> onChanged}) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.ease,
        width: 40, height: 22,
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
            width: 18, height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle, color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4, offset: const Offset(0, 1))],
            ),
          ),
        ),
      ),
    );
  }
}

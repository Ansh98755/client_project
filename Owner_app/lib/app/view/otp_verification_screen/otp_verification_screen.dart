// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:owner/app/backend/parse/onboarding_parse.dart';
import 'package:owner/app/helper/router.dart';
import 'package:owner/app/util/tt_colors.dart';
import 'package:owner/app/util/tt_text_styles.dart';
import 'package:owner/app/util/tt_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Screen — Step 1b: OTP Verification
// Route : /onboarding/otp-verify
// Receives phone number via Get.arguments (String)
// ─────────────────────────────────────────────────────────────────────────────

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with TickerProviderStateMixin {
  // ── Data passed from AccountCreationScreen ────────────────────────────────
  late final String _phone;       // display string (e.g. "+91 9876543210")
  late final String _mobile;      // digits only
  late final String _countryCode;
  late int _otpId;
  late final String _firstName;
  late final String _lastName;
  late final String _email;
  late final String _password;

  // ── OTP input — 6 individual controllers + focus nodes ────────────────────
  late final List<TextEditingController> _otpControllers;
  late final List<FocusNode> _focusNodes;

  // ── Countdown timer ────────────────────────────────────────────────────────
  late Timer _timer;
  int _remainingSeconds = 300; // 5 minutes
  bool _canResend = false;

  // ── Attempt tracking ───────────────────────────────────────────────────────
  int _attemptsRemaining = 3;

  // ── UI state ────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  String? _otpError;

  // ── Entrance animation ──────────────────────────────────────────────────────
  late final AnimationController _entranceCtrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

  // ────────────────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();

    // Read data from AccountCreationScreen
    final args = (Get.arguments as Map?)?.cast<String, dynamic>() ?? {};
    _phone       = args['phone']?.toString() ?? '';
    _mobile      = args['mobile']?.toString() ?? '';
    _countryCode = args['country_code']?.toString() ?? '';
    _otpId       = (args['otp_id'] as num?)?.toInt() ?? 0;
    _firstName   = args['first_name']?.toString() ?? '';
    _lastName    = args['last_name']?.toString() ?? '';
    _email       = args['email']?.toString() ?? '';
    _password    = args['password']?.toString() ?? '';

    // Build OTP controllers
    _otpControllers = List.generate(6, (_) => TextEditingController());

    // Build focus nodes with backspace-backward logic
    _focusNodes = List.generate(6, (i) {
      return FocusNode(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              _otpControllers[i].text.isEmpty &&
              i > 0) {
            _otpControllers[i - 1].clear();
            _focusNodes[i - 1].requestFocus();
            setState(() {});
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
      );
    });

    // Status bar — dark icons on white header
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));

    // Entrance animation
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

    // Start countdown
    _startTimer();

    // Auto-focus first cell after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _entranceCtrl.dispose();
    for (final c in _otpControllers) { c.dispose(); }
    for (final f in _focusNodes) { f.dispose(); }
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Timer
  // ─────────────────────────────────────────────────────────────────────────────

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  String get _formattedTime {
    if (_remainingSeconds <= 0) return 'Expired';
    final m = _remainingSeconds ~/ 60;
    final s = _remainingSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // OTP value
  // ─────────────────────────────────────────────────────────────────────────────

  String get _currentOtp => _otpControllers.map((c) => c.text).join();

  // ─────────────────────────────────────────────────────────────────────────────
  // Cell appearance
  // ─────────────────────────────────────────────────────────────────────────────

  Color _getCellBg(int index) {
    if (_otpError != null) return TtColors.surface;
    if (_otpControllers[index].text.isNotEmpty) return TtColors.brandLight;
    return TtColors.surface;
  }

  Color _getCellBorder(int index) {
    if (_otpError != null) return TtColors.red;
    if (_otpControllers[index].text.isNotEmpty) return TtColors.brand;
    if (_focusNodes[index].hasFocus) return TtColors.brand;
    return TtColors.borderDef;
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // OTP input handlers
  // ─────────────────────────────────────────────────────────────────────────────

  void _onCellChanged(int index, String value) {
    if (_otpError != null) setState(() => _otpError = null);

    if (value.length == 1) {
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
        _checkAutoSubmit();
      }
    } else if (value.isEmpty) {
      if (index > 0) _focusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  void _onCellTap(int index) {
    _otpControllers[index].selection = TextSelection(
      baseOffset: 0,
      extentOffset: _otpControllers[index].text.length,
    );
  }

  void _checkAutoSubmit() {
    final code = _currentOtp;
    if (code.length == 6) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _handleVerify();
      });
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Verify handler — API call commented out
  // ─────────────────────────────────────────────────────────────────────────────

  Future<void> _handleVerify() async {
    final code = _currentOtp;
    if (code.length < 6) return;

    if (_remainingSeconds <= 0) {
      setState(() => _otpError = 'OTP has expired. Please resend.');
      return;
    }

    setState(() {
      _isLoading = true;
      _otpError = null;
    });

    final response = await Get.find<OnboardingParser>().verifyMobileOtp(
      mobile: _mobile,
      countryCode: _countryCode,
      otp: code,
      otpId: _otpId,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.statusCode == 200) {
      Get.toNamed(
        AppRouter.getAccountTypeRoute(),
        arguments: {
          'first_name': _firstName,
          'last_name': _lastName,
          'email': _email,
          'mobile': _mobile,
          'country_code': _countryCode,
          'password': _password,
        },
      );
    } else {
      setState(() {
        _attemptsRemaining--;
        _otpError = _attemptsRemaining <= 0
            ? 'Too many attempts. Please request a new OTP.'
            : 'Incorrect OTP. $_attemptsRemaining attempt(s) remaining.';
        if (_attemptsRemaining <= 0) _canResend = true;
      });
      _clearCells();
    }
  }

  void _clearCells() {
    for (final c in _otpControllers) {
      c.clear();
    }
    if (mounted) _focusNodes[0].requestFocus();
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Resend handler — API call commented out
  // ─────────────────────────────────────────────────────────────────────────────

  Future<void> _handleResend() async {
    setState(() => _isLoading = true);

    final response = await Get.find<OnboardingParser>().sendMobileOtp(_mobile, _countryCode);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.statusCode == 200) {
      _otpId = (response.body['otp_id'] as num?)?.toInt() ?? _otpId;

      for (final c in _otpControllers) { c.clear(); }
      setState(() {
        _otpError = null;
        _remainingSeconds = 300;
        _canResend = false;
        _attemptsRemaining = 3;
      });

      _timer.cancel();
      _startTimer();
      _focusNodes[0].requestFocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('OTP resent to $_phone',
              style: GoogleFonts.dmSans(fontSize: 12, color: Colors.white)),
          backgroundColor: TtColors.teal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TtTheme.radiusPill)),
          margin: const EdgeInsets.only(bottom: 80, left: 40, right: 40),
          duration: const Duration(milliseconds: 2000),
          elevation: 0,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to resend OTP. Please try again.',
              style: GoogleFonts.dmSans(fontSize: 12, color: Colors.white)),
          backgroundColor: TtColors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TtTheme.radiusPill)),
          margin: const EdgeInsets.only(bottom: 80, left: 40, right: 40),
          duration: const Duration(milliseconds: 2500),
          elevation: 0,
        ),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TtColors.bg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: FadeTransition(
          opacity: _opacityAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              children: [
                _buildStepHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      TtTheme.pagePad,
                      TtTheme.pagePadTopOtp,
                      TtTheme.pagePad,
                      TtTheme.pagePad,
                    ),
                    child: _buildFormContent(),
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
  // Step header — dot[0]=done, dot[1]=active, dots[2..8]=future
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildStepHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: TtColors.surface,
        border: Border(
          bottom: BorderSide(color: TtColors.borderDef, width: 1.0),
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
              if (i == 0) {
                w = TtTheme.dotDoneW;
                color = TtColors.tealMid;
              } else if (i == 1) {
                w = TtTheme.dotActiveW;
                color = TtColors.brand;
              } else {
                w = TtTheme.dotFutureW;
                color = TtColors.borderDef;
              }
              return Padding(
                padding: EdgeInsets.only(right: i < 8 ? TtTheme.dotGap : 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.ease,
                  width: w,
                  height: TtTheme.dotHeight,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(TtTheme.dotRadius),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          // ── Step tag ──────────────────────────────────────────────────────
          Text('STEP 1 OF 8 — VERIFICATION', style: TtTextStyles.stepTag),
          const SizedBox(height: 3),
          // ── Step title ────────────────────────────────────────────────────
          Text('Verify your number', style: TtTextStyles.stepTitle),
          const SizedBox(height: 3),
          // ── Step subtitle (includes phone number) ─────────────────────────
          Text(
            'Enter the 6-digit OTP sent to $_phone',
            style: TtTextStyles.stepSubtitle,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Form content
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildFormContent() {
    return Column(
      children: [
        _buildOtpGrid(),
        _buildCountdownRow(),
        // Inline error text
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: _otpError != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: Text(
                      _otpError!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: TtColors.red,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 24),
        _buildVerifyButton(),
        const SizedBox(height: 4),
        _buildChangeNumberButton(),
        const SizedBox(height: 12),
        _buildWarningBox(),
        const SizedBox(height: 16),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // OTP grid
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildOtpGrid() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: TtTheme.otpGridVMargin),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(6, (i) {
          final isLast = i == 5;
          return Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : TtTheme.otpCellGap),
            child: _buildOtpCell(i),
          );
        }),
      ),
    );
  }

  Widget _buildOtpCell(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.ease,
      width: TtTheme.otpCellW,
      height: TtTheme.otpCellH,
      decoration: BoxDecoration(
        color: _getCellBg(index),
        border: Border.all(color: _getCellBorder(index), width: 1.5),
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
      ),
      child: TextField(
        controller: _otpControllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: TtTextStyles.otpDigit,
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          fillColor: Colors.transparent,
          filled: true,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (value) => _onCellChanged(index, value),
        onTap: () => _onCellTap(index),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Countdown row
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildCountdownRow() {
    return Column(
      children: [
        _buildTimerText(),
        const SizedBox(height: 8),
        _buildResendLink(),
      ],
    );
  }

  Widget _buildTimerText() {
    if (_remainingSeconds <= 0) {
      return Center(
        child: Text('OTP has expired', style: TtTextStyles.timerCountdown),
      );
    }
    return Center(
      child: RichText(
        text: TextSpan(
          style: TtTextStyles.timerBody,
          children: [
            const TextSpan(text: 'OTP expires in '),
            TextSpan(
              text: _formattedTime,
              style: TtTextStyles.timerCountdown,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResendLink() {
    return Center(
      child: GestureDetector(
        onTap: _canResend ? _handleResend : null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: _canResend ? 1.0 : 0.4,
          child: Text('Resend OTP', style: TtTextStyles.resendLink),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Verify button
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildVerifyButton() {
    final bool enabled = !_isLoading && _currentOtp.length == 6;
    return SizedBox(
      width: double.infinity,
      height: TtTheme.ctaHeight,
      child: ElevatedButton(
        onPressed: enabled ? _handleVerify : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: TtColors.brand,
          disabledBackgroundColor: TtColors.brand.withOpacity(0.4),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TtTheme.radiusMd),
          ),
          padding: EdgeInsets.zero,
          animationDuration: const Duration(milliseconds: 150),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) return TtColors.brandDark;
            return null;
          }),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : Text('Verify & Continue →', style: TtTextStyles.ctaLabel),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Change number button
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildChangeNumberButton() {
    return TextButton(
      onPressed: () => Get.back(),
      style: TextButton.styleFrom(
        foregroundColor: TtColors.text2,
        minimumSize: const Size(double.infinity, 36),
        padding: const EdgeInsets.symmetric(vertical: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        overlayColor: Colors.transparent,
      ),
      child: Text('← Change number', style: TtTextStyles.changeNumber),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Warning info box
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildWarningBox() {
    final String plural = _attemptsRemaining == 1 ? '' : 's';
    return Container(
      decoration: BoxDecoration(
        color: TtColors.amberLight,
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        border: const Border(
          left: BorderSide(color: TtColors.amberMid, width: 3),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: RichText(
        text: TextSpan(
          style: TtTextStyles.warningBody,
          children: [
            const TextSpan(
              text: "Didn't receive the OTP? Check spam or wait for the "
                  'timer to resend. ',
            ),
            TextSpan(
              text: '$_attemptsRemaining attempt$plural remaining.',
              style: TtTextStyles.warningBody.copyWith(
                fontWeight: FontWeight.w600,
                color: TtColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

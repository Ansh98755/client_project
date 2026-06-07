// ignore_for_file: deprecated_member_use

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:owner/app/backend/parse/onboarding_parse.dart';
import 'package:owner/app/helper/router.dart';
import 'package:owner/app/util/tt_colors.dart';
import 'package:owner/app/util/tt_text_styles.dart';
import 'package:owner/app/util/tt_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Enum — password strength levels
// ─────────────────────────────────────────────────────────────────────────────

enum PasswordStrength { none, weak, medium, strong }

// ─────────────────────────────────────────────────────────────────────────────
// Screen — Step 1a: Account Creation
// Route: /onboarding/account-creation
// ─────────────────────────────────────────────────────────────────────────────

class AccountCreationScreen extends StatefulWidget {
  const AccountCreationScreen({super.key});

  @override
  State<AccountCreationScreen> createState() => _AccountCreationScreenState();
}

class _AccountCreationScreenState extends State<AccountCreationScreen>
    with SingleTickerProviderStateMixin {
  // ── Text controllers ────────────────────────────────────────────────────────
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dialController =
      TextEditingController(text: '+91');
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // ── UI state ────────────────────────────────────────────────────────────────
  bool _passwordVisible = false;
  PasswordStrength _pwStrength = PasswordStrength.none;
  bool _isLoading = false;

  /// True after first tap on CTA — enables live inline validation.
  bool _submitted = false;

  // ── Entrance animation ──────────────────────────────────────────────────────
  late final AnimationController _entranceCtrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

  // ────────────────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();

    // Force dark status-bar icons so they read on the white step header.
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Android
      statusBarBrightness: Brightness.light, // iOS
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
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _dialController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Password helpers
  // ─────────────────────────────────────────────────────────────────────────────

  PasswordStrength _evaluatePassword(String v) {
    if (v.isEmpty) return PasswordStrength.none;
    int score = 0;
    if (v.length >= 8) score++;
    if (v.contains(RegExp(r'[A-Z]'))) score++;
    if (v.contains(RegExp(r'[0-9]'))) score++;
    if (v.contains(RegExp(r'[^a-zA-Z0-9]'))) score++;
    if (score <= 1) return PasswordStrength.weak;
    if (score <= 2) return PasswordStrength.medium;
    return PasswordStrength.strong;
  }

  Color _getBarColor(int barIndex) {
    switch (_pwStrength) {
      case PasswordStrength.none:
        return TtColors.borderDef;
      case PasswordStrength.weak:
        return barIndex == 0 ? TtColors.redMid : TtColors.borderDef;
      case PasswordStrength.medium:
        return barIndex <= 1 ? TtColors.amberMid : TtColors.borderDef;
      case PasswordStrength.strong:
        return TtColors.tealMid;
    }
  }

  String _strengthLabel() {
    switch (_pwStrength) {
      case PasswordStrength.none:
        return '';
      case PasswordStrength.weak:
        return 'Weak';
      case PasswordStrength.medium:
        return 'Medium';
      case PasswordStrength.strong:
        return 'Strong password';
    }
  }

  Color _strengthColor() {
    switch (_pwStrength) {
      case PasswordStrength.none:
        return TtColors.text2;
      case PasswordStrength.weak:
        return TtColors.red;
      case PasswordStrength.medium:
        return TtColors.amberMid;
      case PasswordStrength.strong:
        return TtColors.teal;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Validation helpers
  // ─────────────────────────────────────────────────────────────────────────────

  String? get _firstNameError =>
      _submitted && _firstNameController.text.trim().isEmpty
          ? 'Please enter your first name'
          : null;

  String? get _lastNameError =>
      _submitted && _lastNameController.text.trim().isEmpty
          ? 'Please enter your last name'
          : null;

  String? get _emailError => _submitted &&
          !RegExp(r'^[\w\.\+]+@[\w]+\.[a-z]{2,}$')
              .hasMatch(_emailController.text.trim())
      ? 'Enter a valid email address'
      : null;

  String? get _phoneError => _submitted &&
          !RegExp(r'^\d{10}$').hasMatch(_phoneController.text.trim())
      ? 'Enter a valid 10-digit mobile number'
      : null;

  String? get _passwordError => _submitted &&
          (_pwStrength == PasswordStrength.none ||
              _pwStrength == PasswordStrength.weak)
      ? 'Password must be at least Medium strength'
      : null;

  bool get _formValid =>
      _firstNameError == null &&
      _lastNameError == null &&
      _emailError == null &&
      _phoneError == null &&
      _passwordError == null;

  // ─────────────────────────────────────────────────────────────────────────────
  // Submit handler — API call commented out; wire up when backend is ready
  // ─────────────────────────────────────────────────────────────────────────────

  Future<void> _handleSubmit() async {
    setState(() => _submitted = true);
    if (!_formValid) return;

    setState(() => _isLoading = true);

    final mobile = _phoneController.text.trim();
    final countryCode = _dialController.text.trim();

    final response = await Get.find<OnboardingParser>().sendMobileOtp(mobile, countryCode);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.statusCode == 200) {
      final body = Map<String, dynamic>.from(response.body as Map);
      final userMap = body['user'];

      if (userMap != null) {
        // ── Existing user ────────────────────────────────────────────────────
        // The API returned a user object + token — this phone is already registered.
        // Save the token and resume at their current onboarding step.
        final parser = Get.find<OnboardingParser>();
        final token  = body['token']?.toString() ?? '';
        parser.saveExistingUser(
          Map<String, dynamic>.from(userMap as Map),
          token: token,
        );

        final step = parser.getOnboardingStep();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'This number is already registered. Resuming your onboarding…',
              style: TtTextStyles.toast,
            ),
            backgroundColor: const Color(0xFFEF9F27),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TtTheme.radiusPill),
            ),
            margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
            duration: const Duration(milliseconds: 2500),
            elevation: 0,
          ),
        );

        Get.offAllNamed(AppRouter.routeForOnboardingStep(step));
      } else {
        // ── New user ─────────────────────────────────────────────────────────
        // OTP was sent — proceed to OTP verification screen.
        final otpId = (body['otp_id'] as num?)?.toInt() ?? 0;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ OTP sent to $countryCode $mobile', style: TtTextStyles.toast),
            backgroundColor: TtColors.toastBg,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TtTheme.radiusPill),
            ),
            margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
            duration: const Duration(milliseconds: 2200),
            elevation: 0,
          ),
        );

        Get.toNamed(
          AppRouter.getOtpVerifyRoute(),
          arguments: {
            'phone': '$countryCode $mobile',
            'mobile': mobile,
            'country_code': countryCode,
            'otp_id': otpId,
            'first_name': _firstNameController.text.trim(),
            'last_name': _lastNameController.text.trim(),
            'email': _emailController.text.trim(),
            'password': _passwordController.text,
          },
        );
      }
    } else {
      final msg = (response.body is Map ? response.body['message'] : null) as String?
          ?? 'Failed to send OTP. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg, style: TtTextStyles.toast),
          backgroundColor: TtColors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TtTheme.radiusPill),
          ),
          margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
          duration: const Duration(milliseconds: 3000),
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
                    padding: const EdgeInsets.all(TtTheme.pagePad),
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
  // Step header (fixed, non-scrolling)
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
              final bool isActive = i == 0;
              return Padding(
                padding: EdgeInsets.only(right: i < 8 ? TtTheme.dotGap : 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.ease,
                  width: isActive ? TtTheme.dotActiveW : TtTheme.dotFutureW,
                  height: TtTheme.dotHeight,
                  decoration: BoxDecoration(
                    color: isActive ? TtColors.brand : TtColors.borderDef,
                    borderRadius: BorderRadius.circular(TtTheme.dotRadius),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          // ── Step tag ──────────────────────────────────────────────────────
          Text('STEP 1 OF 8 — ACCOUNT', style: TtTextStyles.stepTag),
          const SizedBox(height: 3),
          // ── Step title ────────────────────────────────────────────────────
          Text('Create your account', style: TtTextStyles.stepTitle),
          const SizedBox(height: 3),
          // ── Step subtitle ─────────────────────────────────────────────────
          Text(
            'Join TrimTime as a beauty professional',
            style: TtTextStyles.stepSubtitle,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Form (scrollable content)
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildFormContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // First Name + Last Name
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildField(
                label: 'FIRST NAME',
                controller: _firstNameController,
                hint: 'Raju',
                errorText: _firstNameError,
              ),
            ),
            const SizedBox(width: TtTheme.inlineGap),
            Expanded(
              child: _buildField(
                label: 'LAST NAME',
                controller: _lastNameController,
                hint: 'Thakur',
                errorText: _lastNameError,
              ),
            ),
          ],
        ),
        const SizedBox(height: TtTheme.fieldGap),

        // Email
        _buildField(
          label: 'EMAIL ADDRESS',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          hint: 'raju@trimtime.in',
          errorText: _emailError,
        ),
        const SizedBox(height: TtTheme.fieldGap),

        // Mobile number
        Text('MOBILE NUMBER', style: TtTextStyles.fieldLabel),
        const SizedBox(height: TtTheme.labelGap),
        _buildMobileRow(),
        if (_phoneError != null) ...[
          const SizedBox(height: 3),
          Text(_phoneError!, style: TtTextStyles.fieldError),
        ],
        const SizedBox(height: TtTheme.fieldGap),

        // Password
        _buildPasswordField(),
        const SizedBox(height: TtTheme.fieldGap),

        // OTP info box
        _buildOtpInfoBox(),

        // CTA button (info box already has 12px margin-bottom)
        _buildCtaButton(),
        const SizedBox(height: 12),

        // Sign-in link
        _buildSignInLink(),
        const SizedBox(height: 16),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Shared input decoration
  // ─────────────────────────────────────────────────────────────────────────────

  InputDecoration _inputDeco({
    String? hint,
    bool hasError = false,
    Widget? suffixIcon,
    BoxConstraints? suffixConstraints,
  }) {
    final Color borderColor = hasError ? TtColors.redMid : TtColors.borderDef;
    final Color focusBorderColor = hasError ? TtColors.redMid : TtColors.brand;

    return InputDecoration(
      filled: true,
      fillColor: TtColors.surface,
      hintText: hint,
      hintStyle: TtTextStyles.inputHint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        borderSide: BorderSide(color: borderColor, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        borderSide: BorderSide(color: focusBorderColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        borderSide: const BorderSide(color: TtColors.redMid, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        borderSide: const BorderSide(color: TtColors.redMid, width: 1.5),
      ),
      border: InputBorder.none,
      suffixIcon: suffixIcon,
      suffixIconConstraints: suffixConstraints,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Labeled text field
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TtTextStyles.fieldLabel),
        const SizedBox(height: TtTheme.labelGap),
        SizedBox(
          height: TtTheme.inputHeight,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: TtTextStyles.inputText,
            decoration: _inputDeco(hint: hint, hasError: errorText != null),
            onChanged: (_) {
              if (_submitted) setState(() {});
            },
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 3),
          Text(errorText, style: TtTextStyles.fieldError),
        ],
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Mobile number row (dial-code + phone number)
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildMobileRow() {
    return Row(
      children: [
        // Country dial-code
        SizedBox(
          width: TtTheme.dialCodeW,
          height: TtTheme.inputHeight,
          child: TextField(
            controller: _dialController,
            textAlign: TextAlign.center,
            style: TtTextStyles.inputText,
            decoration: _inputDeco(hasError: _phoneError != null),
          ),
        ),
        const SizedBox(width: TtTheme.inlineGap),
        // Phone number
        Expanded(
          child: SizedBox(
            height: TtTheme.inputHeight,
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: TtTextStyles.inputText,
              decoration: _inputDeco(
                hint: '9876543210',
                hasError: _phoneError != null,
              ),
              onChanged: (_) {
                if (_submitted) setState(() {});
              },
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Password field + strength indicator
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PASSWORD', style: TtTextStyles.fieldLabel),
        const SizedBox(height: TtTheme.labelGap),
        SizedBox(
          height: TtTheme.inputHeight,
          child: TextField(
            controller: _passwordController,
            obscureText: !_passwordVisible,
            style: TtTextStyles.inputText,
            onChanged: (v) =>
                setState(() => _pwStrength = _evaluatePassword(v)),
            decoration: _inputDeco(
              hasError: _passwordError != null,
              suffixIcon: GestureDetector(
                onTap: () =>
                    setState(() => _passwordVisible = !_passwordVisible),
                child: Icon(
                  _passwordVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 16,
                  color: TtColors.text2,
                ),
              ),
              suffixConstraints:
                  const BoxConstraints(minWidth: 40, minHeight: TtTheme.inputHeight),
            ),
          ),
        ),
        const SizedBox(height: 5),
        _buildStrengthBars(),
        const SizedBox(height: 3),
        _buildStrengthLabel(),
        if (_passwordError != null) ...[
          const SizedBox(height: 3),
          Text(_passwordError!, style: TtTextStyles.fieldError),
        ],
      ],
    );
  }

  // ── Strength bars ────────────────────────────────────────────────────────────

  Widget _buildStrengthBars() {
    return Row(
      children: List.generate(3, (i) {
        final bool isLast = i == 2;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : TtTheme.strengthBarGap),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.ease,
              height: TtTheme.strengthBarH,
              decoration: BoxDecoration(
                color: _getBarColor(i),
                borderRadius:
                    BorderRadius.circular(TtTheme.strengthBarRadius),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ── Strength label ───────────────────────────────────────────────────────────

  Widget _buildStrengthLabel() {
    final bool isStrong = _pwStrength == PasswordStrength.strong;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Align(
        key: ValueKey(_pwStrength),
        alignment: Alignment.centerLeft,
        child: Text(
          _strengthLabel(),
          style: (isStrong
                  ? TtTextStyles.strengthStrong
                  : TtTextStyles.strengthNormal)
              .copyWith(color: _strengthColor()),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // OTP info box
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildOtpInfoBox() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: TtColors.tealLight,
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        border: const Border(
          left: BorderSide(color: TtColors.tealMid, width: 3),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: RichText(
        text: TextSpan(
          style: TtTextStyles.otpInfo,
          children: [
            const TextSpan(text: 'We will send a '),
            TextSpan(
              text: '6-digit OTP',
              style: TtTextStyles.otpInfo.copyWith(
                fontWeight: FontWeight.w600,
                color: TtColors.text,
              ),
            ),
            const TextSpan(
              text: ' to your mobile number. OTP expires in 5 minutes.',
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // CTA button
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildCtaButton() {
    return SizedBox(
      width: double.infinity,
      height: TtTheme.ctaHeight,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleSubmit,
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
            : Text('Send OTP & Continue →', style: TtTextStyles.ctaLabel),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Sign-in link
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildSignInLink() {
    return Center(
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(text: 'Already registered? ', style: TtTextStyles.signInPrompt),
            TextSpan(
              text: 'Sign in',
              style: TtTextStyles.signInAction,
              recognizer: TapGestureRecognizer()
                ..onTap = () => Get.toNamed(AppRouter.getSigninRoute()),
            ),
          ],
        ),
      ),
    );
  }
}

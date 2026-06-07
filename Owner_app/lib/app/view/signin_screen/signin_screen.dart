// ignore_for_file: deprecated_member_use

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:owner/app/backend/parse/login_parse.dart';
import 'package:owner/app/backend/parse/onboarding_parse.dart';
import 'package:owner/app/controller/tabs_controller.dart';
import 'package:owner/app/helper/router.dart';
import 'package:owner/app/util/tt_colors.dart';
import 'package:owner/app/util/tt_text_styles.dart';
import 'package:owner/app/util/tt_theme.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passController  = TextEditingController();

  bool _passVisible = false;
  bool _isLoading   = false;

  String? _emailError;
  String? _passError;

  late final AnimationController _entranceCtrl;
  late final Animation<double>   _opacityAnim;
  late final Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut));
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(
            CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut));
    _entranceCtrl.forward();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  // ── Validation ───────────────────────────────────────────────────────────────

  bool _validate() {
    String? emailErr;
    String? passErr;
    if (_emailController.text.trim().isEmpty) {
      emailErr = 'Email is required';
    } else if (!_emailController.text.trim().contains('@')) {
      emailErr = 'Enter a valid email';
    }
    if (_passController.text.isEmpty) {
      passErr = 'Password is required';
    }
    setState(() {
      _emailError = emailErr;
      _passError  = passErr;
    });
    return emailErr == null && passErr == null;
  }

  // ── API error extraction ─────────────────────────────────────────────────────

  String _extractError(Response response, String fallback) {
    final body = response.body;
    if (body is Map) {
      final msg = body['message'] ?? body['error'];
      if (msg != null) return msg.toString();
      final detail = body['detail'];
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map) return first['msg']?.toString() ?? fallback;
      }
    }
    return fallback;
  }

  // ── Sign-in handler ──────────────────────────────────────────────────────────

  Future<void> _handleSignIn() async {
    if (!_validate()) return;
    setState(() => _isLoading = true);

    final parser = Get.find<LoginParser>();
    final email  = _emailController.text.trim();
    final password = _passController.text;

    final response = await parser.onLogin({'email': email, 'password': password});

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.statusCode == 200) {
      final myMap = Map<String, dynamic>.from(response.body as Map);
      final user  = myMap['user'];
      final token = myMap['token']?.toString() ?? '';

      if (user == null || token.isEmpty) {
        _showError('Login failed. Please try again.');
        return;
      }

      // Save token + user info via LoginParser (key 'token' shared with OnboardingParser)
      parser.saveToken(token);
      parser.saveInfo(
        user['id'].toString(),
        user['first_name']?.toString() ?? '',
        user['last_name']?.toString() ?? '',
        user['cover']?.toString() ?? '',
        user['email']?.toString() ?? '',
        user['mobile']?.toString() ?? '',
        user['type']?.toString() ?? '',
      );

      // Also persist uid into OnboardingParser so getUid() works for service APIs
      final uid = int.tryParse(user['id'].toString()) ?? 0;
      Get.find<OnboardingParser>().saveUid(uid);

      final type = user['type']?.toString() ?? '';
      if (type == 'individual') {
        final ind = myMap['individual'] as Map? ?? {};
        parser.saveOtherInfo(
          '${user['first_name']} ${user['last_name']}',
          user['cover']?.toString() ?? '',
          ind['background']?.toString() ?? 'NA',
          double.tryParse(ind['rating']?.toString() ?? '0') ?? 0,
          ind['total_rating']?.toString() ?? '0',
        );
      } else {
        final salon = myMap['salon'] as Map? ?? {};
        parser.saveOtherInfo(
          salon['name']?.toString() ?? '',
          salon['cover']?.toString() ?? '',
          'NA',
          double.tryParse(salon['rating']?.toString() ?? '0') ?? 0,
          salon['total_rating']?.toString() ?? '0',
        );
      }

      final fcm = parser.getFcmToken();
      if (fcm.isNotEmpty) {
        await parser.updateProfile(
            {'id': user['id'].toString(), 'fcm_token': fcm}, token);
      }

      if (!mounted) return;
      Get.delete<TabsController>(force: true);
      Get.offAllNamed(AppRouter.getOwnerDashboardRoute());
    } else {
      final msg = _extractError(response, 'Incorrect email or password.');
      _showError(msg);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: TtTextStyles.toast),
      backgroundColor: TtColors.red,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TtTheme.radiusPill)),
      margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
      duration: const Duration(milliseconds: 3000),
      elevation: 0,
    ));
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      TtTheme.pagePad,
                      24,
                      TtTheme.pagePad,
                      TtTheme.pagePad,
                    ),
                    child: _buildForm(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: TtColors.surface,
        border: Border(
          bottom: BorderSide(color: TtColors.borderDef, width: 1.0),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SIGN IN', style: TtTextStyles.stepTag),
          const SizedBox(height: 3),
          Text('Welcome back', style: TtTextStyles.stepTitle),
          const SizedBox(height: 3),
          Text('Sign in to your TrimTime owner account',
              style: TtTextStyles.stepSubtitle),
        ],
      ),
    );
  }

  // ── Form ─────────────────────────────────────────────────────────────────────

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildEmailField(),
        const SizedBox(height: TtTheme.fieldGap),

        _buildPasswordField(),
        const SizedBox(height: 6),

        _buildForgotLink(),
        const SizedBox(height: TtTheme.fieldGap),

        _buildSignInButton(),
        const SizedBox(height: 12),

        _buildDivider(),
        const SizedBox(height: 12),

        _buildCreateAccountLink(),
        const SizedBox(height: 16),
      ],
    );
  }

  // ── Input decoration ─────────────────────────────────────────────────────────

  InputDecoration _inputDeco({String? hint, bool hasError = false, Widget? suffixIcon, BoxConstraints? suffixConstraints}) {
    final Color border      = hasError ? TtColors.redMid : TtColors.borderDef;
    final Color focusBorder = hasError ? TtColors.redMid : TtColors.brand;
    return InputDecoration(
      filled: true,
      fillColor: TtColors.surface,
      hintText: hint,
      hintStyle: TtTextStyles.inputHint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        borderSide: BorderSide(color: border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        borderSide: BorderSide(color: focusBorder, width: 1.5),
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

  // ── Email field ──────────────────────────────────────────────────────────────

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('EMAIL', style: TtTextStyles.fieldLabel),
        const SizedBox(height: TtTheme.labelGap),
        SizedBox(
          height: TtTheme.inputHeight,
          child: TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: TtTextStyles.inputText,
            decoration: _inputDeco(
              hint: 'you@example.com',
              hasError: _emailError != null,
            ),
            onChanged: (_) => setState(() => _emailError = null),
          ),
        ),
        if (_emailError != null) ...[
          const SizedBox(height: 3),
          Text(_emailError!, style: TtTextStyles.fieldError),
        ],
      ],
    );
  }

  // ── Password field ───────────────────────────────────────────────────────────

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PASSWORD', style: TtTextStyles.fieldLabel),
        const SizedBox(height: TtTheme.labelGap),
        SizedBox(
          height: TtTheme.inputHeight,
          child: TextField(
            controller: _passController,
            obscureText: !_passVisible,
            style: TtTextStyles.inputText,
            decoration: _inputDeco(
              hasError: _passError != null,
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _passVisible = !_passVisible),
                child: Icon(
                  _passVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 16,
                  color: TtColors.text2,
                ),
              ),
              suffixConstraints:
                  const BoxConstraints(minWidth: 40, minHeight: TtTheme.inputHeight),
            ),
            onChanged: (_) => setState(() => _passError = null),
          ),
        ),
        if (_passError != null) ...[
          const SizedBox(height: 3),
          Text(_passError!, style: TtTextStyles.fieldError),
        ],
      ],
    );
  }

  // ── Forgot password link ─────────────────────────────────────────────────────

  Widget _buildForgotLink() {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () => Get.toNamed(AppRouter.getVerifyRoute()),
        child: Text('Forgot password?', style: TtTextStyles.signInAction),
      ),
    );
  }

  // ── Sign-in button ───────────────────────────────────────────────────────────

  Widget _buildSignInButton() {
    return SizedBox(
      width: double.infinity,
      height: TtTheme.ctaHeight,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleSignIn,
        style: ElevatedButton.styleFrom(
          backgroundColor: TtColors.brand,
          disabledBackgroundColor: TtColors.brand.withOpacity(0.4),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TtTheme.radiusMd)),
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
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text('Sign In →', style: TtTextStyles.ctaLabel),
      ),
    );
  }

  // ── Divider ──────────────────────────────────────────────────────────────────

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: TtColors.borderDef, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('or', style: TtTextStyles.stepSubtitle),
        ),
        const Expanded(child: Divider(color: TtColors.borderDef, thickness: 1)),
      ],
    );
  }

  // ── Create account link ──────────────────────────────────────────────────────

  Widget _buildCreateAccountLink() {
    return Center(
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(text: 'New here? ', style: TtTextStyles.signInPrompt),
            TextSpan(
              text: 'Create an account',
              style: TtTextStyles.signInAction,
              recognizer: TapGestureRecognizer()
                ..onTap = () => Get.offNamed(AppRouter.getInitialRoute()),
            ),
          ],
        ),
      ),
    );
  }
}

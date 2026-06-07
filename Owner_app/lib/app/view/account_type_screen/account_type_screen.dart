// ignore_for_file: deprecated_member_use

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
// Enum
// ─────────────────────────────────────────────────────────────────────────────

enum AccountType { salonOwner, freelancer }

// ─────────────────────────────────────────────────────────────────────────────
// Screen — Step 2: Account Type Selection
// Route: /onboarding/account-type
// ─────────────────────────────────────────────────────────────────────────────

class AccountTypeScreen extends StatefulWidget {
  const AccountTypeScreen({super.key});

  @override
  State<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends State<AccountTypeScreen>
    with SingleTickerProviderStateMixin {
  // ── Selection state — Salon Owner pre-selected ─────────────────────────────
  AccountType _selectedType = AccountType.salonOwner;
  bool _isLoading = false;

  // ── User data passed from OTP screen ────────────────────────────────────────
  late final Map<String, dynamic> _userData;

  // ── Entrance animation ──────────────────────────────────────────────────────
  late final AnimationController _entranceCtrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

  // ────────────────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();

    _userData = (Get.arguments as Map?)?.cast<String, dynamic>() ?? {};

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
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Continue handler — API call commented out
  // ─────────────────────────────────────────────────────────────────────────────

  Future<void> _handleContinue() async {
    setState(() => _isLoading = true);

    final accountType =
        _selectedType == AccountType.salonOwner ? 'salon' : 'individual';

    final response = await Get.find<OnboardingParser>().registerOwner(
      accountType: accountType,
      firstName: _userData['first_name']?.toString() ?? '',
      lastName: _userData['last_name']?.toString() ?? '',
      email: _userData['email']?.toString() ?? '',
      mobile: _userData['mobile']?.toString() ?? '',
      countryCode: _userData['country_code']?.toString() ?? '',
      password: _userData['password']?.toString() ?? '',
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body  = response.body is Map
          ? Map<String, dynamic>.from(response.body as Map)
          : <String, dynamic>{};
      final token = body['token']?.toString() ?? '';
      final user  = body['user'];
      final parser = Get.find<OnboardingParser>();

      if (token.isNotEmpty) parser.saveToken(token);
      if (user is Map) {
        final userMap = Map<String, dynamic>.from(user);
        parser.saveExistingUser(userMap, token: token);
      } else {
        parser.saveOnboardingStep(3);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ Account created! Let\'s set up your business.',
              style: TtTextStyles.toast),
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

      Get.toNamed(AppRouter.getBusinessIdentityRoute());
    } else {
      final body = response.body;
      String msg = 'Registration failed. Please try again.';
      if (body is Map) {
        final detail = body['message'] ?? body['detail'] ?? body['error'];
        if (detail != null) msg = detail.toString();
      }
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStepHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      TtTheme.pagePad,
                      TtTheme.pagePadTopAccountType,
                      TtTheme.pagePad,
                      TtTheme.pagePad,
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
  // Step header — dot[0]=done, dot[1]=done, dot[2]=active, dot[3..8]=future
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
              if (i < 2) {
                w = TtTheme.dotDoneW;
                color = TtColors.tealMid;
              } else if (i == 2) {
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
          Text('STEP 2 OF 8 — ACCOUNT TYPE', style: TtTextStyles.stepTag),
          const SizedBox(height: 3),
          Text('How do you work?', style: TtTextStyles.stepTitle),
          const SizedBox(height: 3),
          Text(
            'This determines which features are available to you',
            style: TtTextStyles.stepSubtitle,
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
        _buildCardGrid(),
        _buildHintBox(),
        _buildContinueButton(),
        const SizedBox(height: 16),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Card grid
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildCardGrid() {
    return Container(
      margin: const EdgeInsets.only(bottom: TtTheme.cardGridMb),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildAccountCard(
              type: AccountType.salonOwner,
              icon: '🏪',
              label: 'Salon Owner',
              sublabel: 'Manage team, multiple counters & a physical shop',
            ),
          ),
          const SizedBox(width: TtTheme.cardGap),
          Expanded(
            child: _buildAccountCard(
              type: AccountType.freelancer,
              icon: '✂️',
              label: 'Freelancer',
              sublabel: 'Solo professional, self-managed schedule',
            ),
          ),
        ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Account type card
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildAccountCard({
    required AccountType type,
    required String icon,
    required String label,
    required String sublabel,
  }) {
    final bool isSelected = _selectedType == type;

    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.ease,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? TtColors.brandLight : TtColors.surface,
          border: Border.all(
            color: isSelected ? TtColors.brand : TtColors.borderDef,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(TtTheme.radiusLg),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildRadioBubble(isSelected),
            const SizedBox(height: 8),
            // Icon
            Text(
              icon,
              style: const TextStyle(fontSize: 26),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            // Card name
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: TtTheme.fontBody,
                fontWeight: FontWeight.w700,
                color: isSelected ? TtColors.brandDark : TtColors.text,
              ),
            ),
            const SizedBox(height: 3),
            // Card sublabel
            Text(
              sublabel,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: TtTheme.fontMicro,
                fontWeight: FontWeight.w400,
                color: isSelected ? TtColors.brand : TtColors.text2,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Radio bubble
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildRadioBubble(bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.ease,
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? TtColors.brand : TtColors.borderDef,
          width: 1.5,
        ),
        color: Colors.transparent,
      ),
      child: Center(
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: isSelected ? 1.0 : 0.0,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: TtColors.brand,
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Dynamic hint box
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildHintBox() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, anim) =>
          FadeTransition(opacity: anim, child: child),
      child: _buildHintBoxContent(key: ValueKey(_selectedType)),
    );
  }

  Widget _buildHintBoxContent({required Key key}) {
    final bool isSalon = _selectedType == AccountType.salonOwner;
    final String boldPart = isSalon ? 'Salon Owner' : 'Freelancer';
    final String restPart = isSalon
        ? ' unlocks Staff Management, Counter Setup, and multi-stylist analytics.'
        : ' mode gives you a single resource and self-managed schedule'
            ' — no staff tools needed.';

    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: TtColors.brandLight,
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        border: const Border(
          left: BorderSide(color: TtColors.brand, width: 3),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: RichText(
        text: TextSpan(
          style: TtTextStyles.otpInfo.copyWith(color: TtColors.text2),
          children: [
            TextSpan(
              text: boldPart,
              style: TtTextStyles.otpInfo.copyWith(
                fontWeight: FontWeight.w600,
                color: TtColors.text,
              ),
            ),
            TextSpan(text: restPart),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Continue button
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      height: TtTheme.ctaHeight,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleContinue,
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
            : Text('Continue →', style: TtTextStyles.ctaLabel),
      ),
    );
  }
}

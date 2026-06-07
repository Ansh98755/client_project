// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:owner/app/helper/router.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Screen 11 — Staff List  (/owner/staff)
// ─────────────────────────────────────────────────────────────────────────────

class StaffListScreen extends StatefulWidget {
  const StaffListScreen({super.key});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen>
    with SingleTickerProviderStateMixin {
  // ── Tokens ──────────────────────────────────────────────────────────────────
  static const Color kBrand      = Color(0xFF534AB7);
  static const Color kAmber      = Color(0xFF854F0B);
  static const Color kAmberLight = Color(0xFFFAEEDA);
  static const Color kAmberMid   = Color(0xFFEF9F27);
  static const Color kTeal       = Color(0xFF0F6E56);
  static const Color kTealLight  = Color(0xFFE1F5EE);
  static const Color kGreen      = Color(0xFF3B6D11);
  static const Color kGreenLight = Color(0xFFEAF3DE);
  static const Color kGreenMid   = Color(0xFF639922);
  static const Color kRed        = Color(0xFFA32D2D);
  static const Color kRedLight   = Color(0xFFFCEBEB);
  static const Color kSurface    = Color(0xFFFFFFFF);
  static const Color kBg         = Color(0xFFF7F6F2);
  static const Color kText       = Color(0xFF2C2C2A);
  static const Color kText2      = Color(0xFF888780);
  static const Color kBorderDef  = Color(0xFFD3D1C7);
  static const double kRadiusMd  = 12.0;
  static const double kRadiusPill= 100.0;
  static const double kPagePad   = 16.0;

  final int _currentTab = 2;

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
    super.dispose();
  }

  void _onTabTap(int index) {
    if (index == _currentTab) return;
    switch (index) {
      case 0: Get.offAllNamed(AppRouter.getOwnerDashboardRoute()); break;
      case 1: Get.toNamed(AppRouter.getOwnerCatalogRoute()); break;
      case 3: Get.toNamed(AppRouter.getOwnerWalletRoute()); break;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _opacityAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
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
      ),
      bottomNavigationBar: _buildBottomNav(),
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
          Text('Staff & Counters', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const Spacer(),
          SizedBox(
            height: 34,
            child: ElevatedButton(
              onPressed: () => Get.toNamed(AppRouter.getAddStaffRoute2()),
              style: ElevatedButton.styleFrom(
                backgroundColor: kBrand, foregroundColor: Colors.white, elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text('+ Add Staff', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text('3 STAFF MEMBERS',
              style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700,
                  color: const Color(0xFFB4B2A9), letterSpacing: 0.9)),
        ),

        // Ravi Kumar — Active, Commission
        _buildStaffCard(
          initials: 'RK', avatarBg: const Color(0xFFCECBF6), avatarText: const Color(0xFF26215C),
          name: 'Ravi Kumar',
          compLabel: '20% comm.', compBg: kAmberLight, compColor: kAmber,
          subtitle: 'Counter 1 · Hair, Beard · Active',
          dotColor: kGreenMid,
          isInactive: false,
          inactiveBadge: false,
        ),

        // Priya Sharma — Active, Salary
        _buildStaffCard(
          initials: 'PS', avatarBg: const Color(0xFF9FE1CB), avatarText: const Color(0xFF085041),
          name: 'Priya Sharma',
          compLabel: '₹18k/mo', compBg: kTealLight, compColor: kTeal,
          subtitle: 'Counter 2 · Skin, Bridal · Active',
          dotColor: kGreenMid,
          isInactive: false,
          inactiveBadge: false,
        ),

        // Arjun Das — Inactive
        _buildStaffCard(
          initials: 'AD', avatarBg: const Color(0xFFFAC775), avatarText: const Color(0xFF633806),
          name: 'Arjun Das',
          compLabel: '15% comm.', compBg: kAmberLight, compColor: kAmber,
          subtitle: 'Counter 3 · Hair, Nails · Login blocked',
          dotColor: kBorderDef,
          isInactive: true,
          inactiveBadge: true,
        ),

        // Amber info box
        Container(
          margin: const EdgeInsets.only(top: 4),
          decoration: const BoxDecoration(
            color: kAmberLight,
            borderRadius: BorderRadius.all(Radius.circular(8)),
            border: Border(left: BorderSide(color: kAmberMid, width: 3)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            'Inactive staff cannot log in. Their historical appointment and revenue data is preserved.',
            style: GoogleFonts.dmSans(fontSize: 12, color: kAmber, height: 1.5),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildStaffCard({
    required String initials,
    required Color avatarBg,
    required Color avatarText,
    required String name,
    required String compLabel,
    required Color compBg,
    required Color compColor,
    required String subtitle,
    required Color dotColor,
    required bool isInactive,
    required bool inactiveBadge,
  }) {
    final card = Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(kRadiusMd),
        border: Border.all(color: kBorderDef, width: 1.0),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: avatarBg),
            child: Center(child: Text(initials,
                style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700, color: avatarText))),
          ),
          const SizedBox(width: 12),
          // Name + badges + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(name, style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
                    const SizedBox(width: 6),
                    // Comp badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: compBg, borderRadius: BorderRadius.circular(kRadiusPill)),
                      child: Text(compLabel, style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w700, color: compColor)),
                    ),
                    if (inactiveBadge) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(color: kRedLight, borderRadius: BorderRadius.circular(kRadiusPill)),
                        child: Text('Inactive', style: GoogleFonts.dmSans(fontSize: 8, fontWeight: FontWeight.w700, color: kRed)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
              ],
            ),
          ),
          // Status dot
          Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor)),
        ],
      ),
    );

    return isInactive ? Opacity(opacity: 0.6, child: card) : card;
  }

  Widget _buildBottomNav() {
    final items = [
      _NavItem(icon: Icons.grid_view_rounded, label: 'Home'),
      _NavItem(icon: Icons.list_alt_rounded, label: 'Catalog'),
      _NavItem(icon: Icons.people_alt_outlined, label: 'Staff'),
      _NavItem(icon: Icons.account_balance_wallet_outlined, label: 'Wallet'),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: kSurface,
        border: Border(top: BorderSide(color: kBorderDef, width: 1.0)),
      ),
      child: BottomNavigationBar(
        backgroundColor: kSurface,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: kBrand,
        unselectedItemColor: kText2,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        selectedLabelStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
        iconSize: 20,
        currentIndex: _currentTab,
        elevation: 0,
        onTap: _onTabTap,
        items: items.map((e) => BottomNavigationBarItem(icon: Icon(e.icon), label: e.label)).toList(),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:owner/app/helper/router.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Screen 9 — Owner Dashboard  (/owner/dashboard)
// ─────────────────────────────────────────────────────────────────────────────

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen>
    with SingleTickerProviderStateMixin {
  // ── Tokens ──────────────────────────────────────────────────────────────────
  static const Color kBrand      = Color(0xFF534AB7);
  static const Color kBrandDark  = Color(0xFF26215C);
  static const Color kBrandLight = Color(0xFFEEEDFE);
  static const Color kTeal       = Color(0xFF0F6E56);
  static const Color kTealLight  = Color(0xFFE1F5EE);
  static const Color kAmber      = Color(0xFF854F0B);
  static const Color kAmberLight = Color(0xFFFAEEDA);
  static const Color kAmberMid   = Color(0xFFEF9F27);
  static const Color kGreenMid   = Color(0xFF639922);
  static const Color kSurface    = Color(0xFFFFFFFF);
  static const Color kBg         = Color(0xFFF7F6F2);
  static const Color kText       = Color(0xFF2C2C2A);
  static const Color kText2      = Color(0xFF888780);
  static const Color kBorderDef  = Color(0xFFD3D1C7);
  static const double kRadiusSm  = 8.0;
  static const double kRadiusMd  = 12.0;
  static const double kRadiusPill= 100.0;
  static const double kPagePad   = 16.0;

  final int _currentTab = 0;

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
      case 1: Get.toNamed(AppRouter.getOwnerCatalogRoute()); break;
      case 2: Get.toNamed(AppRouter.getOwnerStaffRoute()); break;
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
          Container(
            width: 34, height: 34,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: kBrandLight),
            child: Center(
              child: Text('RT', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: kBrandDark)),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('The Fade Studio', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
              Text('Mon 30 Mar · Profile under review', style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: kAmberLight, borderRadius: BorderRadius.circular(kRadiusPill)),
            child: Text('Pending', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: kAmber)),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Amber info box
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: kAmberLight,
            borderRadius: BorderRadius.circular(kRadiusSm),
            border: const Border(left: BorderSide(color: kAmberMid, width: 3)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.dmSans(fontSize: 12, color: kText2, height: 1.5),
              children: [
                TextSpan(text: 'Profile under review. ', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2C2C2A))),
                const TextSpan(text: 'You can add services and staff now. Customers will be able to book once approved.'),
              ],
            ),
          ),
        ),

        // Metrics grid
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.4,
          children: [
            _buildMetricTile('12', 'Bookings today'),
            _buildMetricTile('₹8,400', 'Revenue'),
            _buildMetricTile('3', 'Counters live'),
            _buildMetricTile('74%', 'Utilisation'),
          ],
        ),
        const SizedBox(height: 14),

        // Counter status label
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text('COUNTER STATUS',
              style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700,
                  color: const Color(0xFFB4B2A9), letterSpacing: 0.9)),
        ),

        // Counter status card
        Container(
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorderDef, width: 1.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _buildCounterRow(
                dotColor: kGreenMid,
                name: 'Counter 1 — Ravi',
                subtitle: 'Classic Fade · 10:30–11:00',
                badgeLabel: 'In-progress',
                badgeBg: const Color(0xFFE6F1FB),
                badgeText: const Color(0xFF0C447C),
                isLast: false,
              ),
              _buildCounterRow(
                dotColor: kAmberMid,
                name: 'Counter 2 — Priya',
                subtitle: 'Next: 11:15 Beard Trim',
                badgeLabel: 'Available',
                badgeBg: kTealLight,
                badgeText: kTeal,
                isLast: false,
              ),
              _buildCounterRow(
                dotColor: kBorderDef,
                name: 'Counter 3 — Arjun',
                subtitle: 'Lunch until 2:00 PM',
                badgeLabel: 'Break',
                badgeBg: kAmberLight,
                badgeText: kAmber,
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildMetricTile(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(kRadiusMd),
        border: Border.all(color: kBorderDef, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: GoogleFonts.dmSans(fontSize: 21, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
        ],
      ),
    );
  }

  Widget _buildCounterRow({
    required Color dotColor,
    required String name,
    required String subtitle,
    required String badgeLabel,
    required Color badgeBg,
    required Color badgeText,
    required bool isLast,
  }) {
    return Container(
      decoration: isLast ? null : const BoxDecoration(
        border: Border(bottom: BorderSide(color: kBorderDef, width: 1.0)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
                Text(subtitle, style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(kRadiusPill)),
            child: Text(badgeLabel, style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: badgeText)),
          ),
        ],
      ),
    );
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

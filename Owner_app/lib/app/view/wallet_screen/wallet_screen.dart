// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:owner/app/helper/router.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Screen 13 — Owner Wallet  (/owner/wallet)
// ─────────────────────────────────────────────────────────────────────────────

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with SingleTickerProviderStateMixin {
  // ── Tokens ──────────────────────────────────────────────────────────────────
  static const Color kBrand      = Color(0xFF534AB7);
  static const Color kBrandDark  = Color(0xFF26215C);
  static const Color kBrandMid   = Color(0xFF7F77DD);
  static const Color kTeal       = Color(0xFF0F6E56);
  static const Color kTealMid    = Color(0xFF1D9E75);
  static const Color kAmber      = Color(0xFF854F0B);
  static const Color kAmberLight = Color(0xFFFAEEDA);
  static const Color kAmberMid   = Color(0xFFEF9F27);
  static const Color kGreen      = Color(0xFF3B6D11);
  static const Color kGreenLight = Color(0xFFEAF3DE);
  static const Color kRed        = Color(0xFFA32D2D);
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

  String _activePeriod = 'Today';
  final List<String> _periods = ['Today', 'This week', 'This month', 'Custom'];
  final int _currentTab = 3;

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
      case 2: Get.toNamed(AppRouter.getOwnerStaffRoute()); break;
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
                _buildWithdrawButton(),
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
          Text('Wallet', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('CSV download triggered for selected period',
                    style: GoogleFonts.dmSans(fontSize: 11, color: Colors.white)),
                backgroundColor: const Color(0xE02C2C2A),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusPill)),
                margin: const EdgeInsets.only(bottom: 80, left: 40, right: 40),
                elevation: 0,
              ));
            },
            icon: const Icon(Icons.download_outlined, size: 13, color: kBrand),
            label: Text('Export CSV', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: kBrand)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: kBorderDef),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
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
        _buildHeroCard(),
        _buildPeriodPills(),
        _buildSummaryBar(),
        _buildBarChart(),
        _buildTransactionsHeader(),
        _buildTransactionsList(),
        const SizedBox(height: 8),
      ],
    );
  }

  // ── Hero card ────────────────────────────────────────────────────────────────

  Widget _buildHeroCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: kBrandDark,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x262C2C2A), blurRadius: 20, offset: Offset(0, 8))],
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(top: -50, right: -50,
            child: Container(width: 180, height: 180,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x1F7F77DD)))),
          Positioned(bottom: -35, left: 10,
            child: Container(width: 120, height: 120,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x147F77DD)))),
          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AVAILABLE BALANCE',
                  style: GoogleFonts.dmSans(fontSize: 10, color: Colors.white.withOpacity(0.5), letterSpacing: 0.7)),
              const SizedBox(height: 4),
              Text('₹24,350',
                  style: GoogleFonts.dmSerifDisplay(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 18),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.4,
                children: [
                  _buildWalletTile('₹32,100', 'Total earned', Colors.white),
                  _buildWalletTile('₹3,210', 'Commission paid', const Color(0xFFFDA4A4)),
                  _buildWalletTile('₹4,540', 'Pending', Colors.white),
                  _buildWalletTile('10%', 'Platform rate', Colors.white),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWalletTile(String value, String label, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.09),
        borderRadius: BorderRadius.circular(kRadiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w700, color: valueColor)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.dmSans(fontSize: 10, color: Colors.white.withOpacity(0.45))),
        ],
      ),
    );
  }

  // ── Period pills ─────────────────────────────────────────────────────────────

  Widget _buildPeriodPills() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _periods.map((p) {
            final isOn = p == _activePeriod;
            return GestureDetector(
              onTap: () => setState(() => _activePeriod = p),
              child: Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                decoration: BoxDecoration(
                  color: isOn ? kBrand : Colors.transparent,
                  border: Border.all(color: isOn ? kBrand : kBorderDef, width: 1.0),
                  borderRadius: BorderRadius.circular(kRadiusPill),
                ),
                child: Text(p,
                    style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w500,
                        color: isOn ? Colors.white : kText2)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── Summary bar ──────────────────────────────────────────────────────────────

  Widget _buildSummaryBar() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.8,
        children: [
          _buildSummaryTile('Gross received', '+₹8,400', kTealMid),
          _buildSummaryTile('Platform commission', '−₹840', kRed),
        ],
      ),
    );
  }

  Widget _buildSummaryTile(String label, String value, Color valueColor) {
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
          Text(label, style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w700, color: valueColor)),
        ],
      ),
    );
  }

  // ── Bar chart ────────────────────────────────────────────────────────────────

  Widget _buildBarChart() {
    // Heights in logical px, colors
    final bars = [
      _BarData('Mon', 45, kBrandMid),
      _BarData('Tue', 55, kBrandMid),
      _BarData('Wed', 38, kBrandMid),
      _BarData('Thu', 60, kBrandMid),
      _BarData('Fri', 64, kBrand),
      _BarData('Sat', 28, kBrandMid),
      _BarData('Sun', 0,  kBorderDef),
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorderDef, width: 1.0),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('REVENUE THIS WEEK',
              style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700,
                  color: kText3, letterSpacing: 0.6)),
          const SizedBox(height: 12),
          SizedBox(
            height: 64,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: bars.map((b) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOut,
                        height: b.height.toDouble(),
                        decoration: BoxDecoration(
                          color: b.color,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(3),
                            topRight: Radius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(b.day, style: GoogleFonts.dmSans(fontSize: 9, color: kText3)),
                    ],
                  ),
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: kBrand, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 5),
              Text('Net revenue', style: GoogleFonts.dmSans(fontSize: 10, color: kText2)),
              const SizedBox(width: 12),
              Container(width: 8, height: 8, decoration: BoxDecoration(color: kAmberMid, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 5),
              Text('Commission deducted', style: GoogleFonts.dmSans(fontSize: 10, color: kText2)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Transactions ─────────────────────────────────────────────────────────────

  Widget _buildTransactionsHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('TRANSACTIONS — TODAY',
              style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: kText3, letterSpacing: 0.9)),
          Text('4 entries', style: GoogleFonts.dmSans(fontSize: 10, color: kText2)),
        ],
      ),
    );
  }

  Widget _buildTransactionsList() {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorderDef, width: 1.0),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // 1: Siddharth M. — Credit
          _buildTxRow(
            name: 'Siddharth M.',
            badgeLabel: '+Credit', badgeBg: kGreenLight, badgeColor: kGreen,
            meta: '10:30 AM · Online booking · Counter 1',
            amount: '+₹450', amountColor: kTealMid,
            calcSpans: [
              TextSpan(text: '₹500 gross ', style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
              TextSpan(text: '− ₹50 commission (10%)', style: GoogleFonts.dmSans(fontSize: 11, color: kRed)),
              TextSpan(text: ' = ', style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
              TextSpan(text: '₹450 credited', style: GoogleFonts.dmSans(fontSize: 11, color: kTeal)),
            ],
            dimmed: false,
            isLast: false,
          ),
          // 2: Walk-in (Cash) — reference only
          _buildTxRow(
            name: 'Walk-in (Cash)',
            badgeLabel: 'Cash', badgeBg: kGrayLight, badgeColor: kGray,
            meta: '11:00 AM · Walk-in · Counter 2',
            amount: '₹150', amountColor: kText3,
            calcSpans: [
              TextSpan(
                text: 'Cash — not in wallet · Reference only · Does not affect withdrawable balance',
                style: GoogleFonts.dmSans(fontSize: 11, color: kText3, fontStyle: FontStyle.italic),
              ),
            ],
            dimmed: true,
            isLast: false,
          ),
          // 3: Amrita K. — Credit
          _buildTxRow(
            name: 'Amrita K.',
            badgeLabel: '+Credit', badgeBg: kGreenLight, badgeColor: kGreen,
            meta: '11:45 AM · Online booking · Home service',
            amount: '+₹2,250', amountColor: kTealMid,
            calcSpans: [
              TextSpan(text: '₹2,500 gross ', style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
              TextSpan(text: '− ₹250 commission (10%)', style: GoogleFonts.dmSans(fontSize: 11, color: kRed)),
              TextSpan(text: ' = ', style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
              TextSpan(text: '₹2,250 credited', style: GoogleFonts.dmSans(fontSize: 11, color: kTeal)),
            ],
            dimmed: false,
            isLast: false,
          ),
          // 4: Platform commission — Debit
          _buildTxRow(
            name: 'Platform commission',
            badgeLabel: 'Debit', badgeBg: kAmberLight, badgeColor: kAmber,
            meta: 'Auto-deducted end of day',
            amount: '−₹840', amountColor: kRed,
            calcSpans: [
              TextSpan(text: '10% on ₹8,400 total online bookings today',
                  style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
            ],
            dimmed: false,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTxRow({
    required String name,
    required String badgeLabel,
    required Color badgeBg,
    required Color badgeColor,
    required String meta,
    required String amount,
    required Color amountColor,
    required List<InlineSpan> calcSpans,
    required bool dimmed,
    required bool isLast,
  }) {
    final content = Container(
      decoration: isLast ? null : const BoxDecoration(
        border: Border(bottom: BorderSide(color: kBorderDef, width: 1.0)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(name, style: GoogleFonts.dmSans(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: dimmed ? kText2 : kText,
                        )),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(kRadiusPill)),
                          child: Text(badgeLabel,
                              style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: badgeColor)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(meta, style: GoogleFonts.dmSans(fontSize: 10, color: kText3)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(amount, style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w700, color: amountColor)),
            ],
          ),
          const SizedBox(height: 4),
          RichText(text: TextSpan(children: calcSpans)),
        ],
      ),
    );
    return dimmed ? Opacity(opacity: 0.7, child: content) : content;
  }

  // ── Withdraw button ──────────────────────────────────────────────────────────

  Widget _buildWithdrawButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      color: kBg,
      child: SizedBox(
        width: double.infinity, height: 48,
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: kTeal, foregroundColor: Colors.white, elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('⊕ ', style: TextStyle(fontSize: 16, color: Colors.white)),
              Text('Withdraw ₹24,350 to Bank',
                  style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Bottom nav ───────────────────────────────────────────────────────────────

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

class _BarData {
  final String day;
  final int height;
  final Color color;
  const _BarData(this.day, this.height, this.color);
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

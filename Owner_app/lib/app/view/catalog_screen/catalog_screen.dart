// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:owner/app/backend/parse/onboarding_parse.dart';
import 'package:owner/app/env.dart';
import 'package:owner/app/helper/router.dart';
import 'package:owner/app/util/json_parser.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Screen 10 — Service Catalog  (/owner/catalog)
// ─────────────────────────────────────────────────────────────────────────────

class _ServiceModel {
  final int id;
  final String name;
  final String cover;
  final bool coverIsDefault;
  final int duration;
  final int price;
  final int off;
  final int discount;
  final String categoryName;

  const _ServiceModel({
    required this.id,
    required this.name,
    required this.cover,
    required this.coverIsDefault,
    required this.duration,
    required this.price,
    required this.off,
    required this.discount,
    required this.categoryName,
  });

  factory _ServiceModel.fromJson(Map<String, dynamic> json) {
    final cate = json['web_cates_data'];
    String cateName = '';
    if (cate is Map) {
      cateName = Map<String, dynamic>.from(cate).parseString('name') ?? '';
    }
    return _ServiceModel(
      id: (json.parseDouble('id') ?? 0).toInt(),
      name: json.parseString('name') ?? '',
      cover: json.parseString('cover') ?? '',
      coverIsDefault: (json.parseInt('cover_is_default') ?? 1) == 1,
      duration: (json.parseDouble('duration') ?? 0).toInt(),
      price: (json.parseDouble('price') ?? 0).toInt(),
      off: (json.parseDouble('off') ?? 0).toInt(),
      discount: (json.parseDouble('discount') ?? 0).toInt(),
      categoryName: cateName,
    );
  }
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen>
    with SingleTickerProviderStateMixin {
  // ── Tokens ──────────────────────────────────────────────────────────────────
  static const Color kBrand      = Color(0xFF534AB7);
  static const Color kBrandDark  = Color(0xFF26215C);
  static const Color kBrandLight = Color(0xFFEEEDFE);
  static const Color kBrandMid   = Color(0xFF7F77DD);
  static const Color kSurface    = Color(0xFFFFFFFF);
  static const Color kBg         = Color(0xFFF7F6F2);
  static const Color kText       = Color(0xFF2C2C2A);
  static const Color kText2      = Color(0xFF888780);
  static const Color kBorderDef  = Color(0xFFD3D1C7);
  static const Color kGrayLight  = Color(0xFFF1EFE8);
  static const Color kGray       = Color(0xFF5F5E5A);
  static const double kRadiusSm  = 8.0;
  static const double kRadiusPill = 100.0;
  static const double kPagePad   = 16.0;

  String _activeFilter = 'All';
  List<String> _filters = ['All'];
  final int _currentTab = 1;

  List<_ServiceModel> _services = [];
  bool _loadingServices = true;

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
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut));
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(
            CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut));
    _entranceCtrl.forward();
    _loadFilterTabs();
    _loadServices();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadFilterTabs() async {
    final response = await Get.find<OnboardingParser>().getCategories();
    if (!mounted) return;
    if (response.statusCode == 200) {
      final body = response.body;
      List<dynamic> raw = [];
      if (body is List) {
        raw = body;
      } else if (body is Map && body['data'] is List) {
        raw = body['data'] as List;
      }
      final names = raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e).parseString('name') ?? '')
          .where((n) => n.isNotEmpty)
          .toList();
      if (names.isNotEmpty && mounted) {
        setState(() => _filters = ['All', ...names]);
      }
    }
  }

  Future<void> _loadServices() async {
    if (!mounted) return;
    setState(() => _loadingServices = true);

    final response = await Get.find<OnboardingParser>().getAllServices();

    if (!mounted) return;
    setState(() => _loadingServices = false);

    if (response.statusCode == 200) {
      final body = response.body;
      List<dynamic> raw = [];
      if (body is List) {
        raw = body;
      } else if (body is Map && body['data'] is List) {
        raw = body['data'] as List;
      }
      final parsed = raw
          .whereType<Map>()
          .map((e) => _ServiceModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (mounted) setState(() => _services = parsed);
    }
  }

  void _selectFilter(String filter) {
    if (_activeFilter == filter) return;
    setState(() => _activeFilter = filter);
  }

  List<_ServiceModel> get _filteredServices {
    if (_activeFilter == 'All') return _services;
    return _services.where((s) => s.categoryName == _activeFilter).toList();
  }

  Map<String, List<_ServiceModel>> get _groupedServices {
    final map = <String, List<_ServiceModel>>{};
    for (final s in _filteredServices) {
      (map[s.categoryName] ??= []).add(s);
    }
    return map;
  }

  void _onTabTap(int index) {
    if (index == _currentTab) return;
    switch (index) {
      case 0:
        Get.offAllNamed(AppRouter.getOwnerDashboardRoute());
        break;
      case 2:
        Get.toNamed(AppRouter.getOwnerStaffRoute());
        break;
      case 3:
        Get.toNamed(AppRouter.getOwnerWalletRoute());
        break;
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
          Text('Service Catalog',
              style: GoogleFonts.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: kText)),
          const Spacer(),
          SizedBox(
            height: 34,
            child: ElevatedButton(
              onPressed: () => Get.toNamed(AppRouter.getAddServiceRoute()),
              style: ElevatedButton.styleFrom(
                backgroundColor: kBrand,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kRadiusSm)),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text('+ Add',
                  style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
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
        // Filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _filters.map((f) {
              final isOn = f == _activeFilter;
              return GestureDetector(
                onTap: () => _selectFilter(f),
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: isOn ? kBrandLight : Colors.transparent,
                    border: Border.all(
                        color: isOn ? kBrandMid : kBorderDef, width: 1.0),
                    borderRadius: BorderRadius.circular(kRadiusPill),
                  ),
                  child: Text(f,
                      style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight:
                              isOn ? FontWeight.w500 : FontWeight.w400,
                          color: isOn ? kBrandDark : kText2)),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        if (_loadingServices)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_filteredServices.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text('No services found.',
                  style: GoogleFonts.dmSans(fontSize: 14, color: kText2)),
            ),
          )
        else
          ..._buildServiceSections(),

        const SizedBox(height: 16),
      ],
    );
  }

  List<Widget> _buildServiceSections() {
    final grouped = _groupedServices;
    final sections = <Widget>[];

    grouped.forEach((categoryName, services) {
      sections.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(categoryName.toUpperCase(),
              style: GoogleFonts.dmSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFB4B2A9),
                  letterSpacing: 0.9)),
        ),
      );

      sections.add(
        Container(
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorderDef, width: 1.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: services.asMap().entries.map((entry) {
              final isLast = entry.key == services.length - 1;
              return _buildServiceRow(service: entry.value, isLast: isLast);
            }).toList(),
          ),
        ),
      );

      sections.add(const SizedBox(height: 12));
    });

    if (_services.any((s) => s.coverIsDefault)) {
      sections.add(
        Container(
          decoration: BoxDecoration(
            color: kBrandLight,
            borderRadius: BorderRadius.circular(kRadiusSm),
            border: const Border(left: BorderSide(color: kBrand, width: 3)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: RichText(
            text: TextSpan(
              style:
                  GoogleFonts.dmSans(fontSize: 12, color: kText2, height: 1.5),
              children: [
                TextSpan(
                    text: 'Default images explained: ',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C2C2A))),
                const TextSpan(
                    text:
                        'Services without custom photos automatically display a professional category image. Customers see no difference — the "Default img" badge is shown to owners only. Upload a custom image to replace it.'),
              ],
            ),
          ),
        ),
      );
    }

    return sections;
  }

  Widget _thumbFallback(bool isDefault) {
    return Container(
      color: isDefault ? kGrayLight : const Color(0xFF6E8E5A),
      child: Center(
        child: Text(isDefault ? '🗂️' : '✂️',
            style: const TextStyle(fontSize: 18)),
      ),
    );
  }

  Widget _buildServiceRow(
      {required _ServiceModel service, required bool isLast}) {
    final isDefault = service.coverIsDefault;
    final metaParts = <String>[
      '${service.duration} min',
      '₹${service.price}'
    ];
    if (service.discount > 0) metaParts.add('${service.discount}% off');
    final meta = metaParts.join(' · ');

    return GestureDetector(
      onTap: () => Get.toNamed(
        AppRouter.getServiceDetailRoute(),
        arguments: {'id': service.id, 'categoryName': service.categoryName},
      ),
      child: Container(
      decoration: isLast
          ? null
          : const BoxDecoration(
              border:
                  Border(bottom: BorderSide(color: kBorderDef, width: 1.0)),
            ),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          // Thumbnail
          SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(kRadiusSm),
                  child: !isDefault && service.cover.isNotEmpty
                      ? Image.network(
                          '${Environments.imageUrl}${service.cover}',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _thumbFallback(isDefault),
                          loadingBuilder: (_, child, progress) =>
                              progress == null ? child : _thumbFallback(isDefault),
                        )
                      : _thumbFallback(isDefault),
                ),
                if (isDefault)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 13,
                      decoration: const BoxDecoration(
                        color: Color(0xBF5F5E5A),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(kRadiusSm),
                          bottomRight: Radius.circular(kRadiusSm),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text('DEFAULT',
                          style: GoogleFonts.dmSans(
                              fontSize: 6,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.4)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Name + meta
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(service.name,
                          style: GoogleFonts.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: kText)),
                    ),
                    if (isDefault) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: kGrayLight,
                            borderRadius: BorderRadius.circular(4)),
                        child: Text('Default img',
                            style: GoogleFonts.dmSans(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: kGray)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(meta,
                    style: GoogleFonts.dmSans(fontSize: 11, color: kText2)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₹${service.price}',
                  style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: kBrand)),
              if (service.off > 0 && service.off < service.price)
                Text('₹${service.off}',
                    style: GoogleFonts.dmSans(
                        fontSize: 10,
                        color: kText2,
                        decoration: TextDecoration.lineThrough)),
            ],
          ),
        ],
      ),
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
        items: items
            .map((e) =>
                BottomNavigationBarItem(icon: Icon(e.icon), label: e.label))
            .toList(),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

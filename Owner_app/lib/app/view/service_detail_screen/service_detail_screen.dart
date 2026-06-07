// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:owner/app/backend/parse/onboarding_parse.dart';
import 'package:owner/app/env.dart';
import 'package:owner/app/helper/router.dart';
import 'package:owner/app/util/json_parser.dart';

class ServiceDetailScreen extends StatefulWidget {
  const ServiceDetailScreen({super.key});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  // ── Design tokens ────────────────────────────────────────────────────────────
  static const Color kBrand     = Color(0xFF534AB7);
  static const Color kBrandLight = Color(0xFFEEEDFE);
  static const Color kTeal      = Color(0xFF0F6E56);
  static const Color kTealLight = Color(0xFFE6F4F0);
  static const Color kSurface   = Color(0xFFFFFFFF);
  static const Color kBg        = Color(0xFFF7F6F2);
  static const Color kText      = Color(0xFF2C2C2A);
  static const Color kText2     = Color(0xFF888780);
  static const Color kBorderDef = Color(0xFFD3D1C7);
  static const Color kGrayLight = Color(0xFFF1EFE8);
  static const Color kGray      = Color(0xFF5F5E5A);
  static const double kRadius   = 12.0;
  static const double kPad      = 16.0;

  // ── State ────────────────────────────────────────────────────────────────────
  late final int _serviceId;
  late final String _categoryName;

  Map<String, dynamic>? _service;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    _serviceId    = args['id'] as int? ?? 0;
    _categoryName = args['categoryName'] as String? ?? '';
    _fetchService();
  }

  Future<void> _fetchService() async {
    final response = await Get.find<OnboardingParser>().getServiceById(_serviceId);
    if (!mounted) return;
    if (response.statusCode == 200 && response.body is Map) {
      final body = Map<String, dynamic>.from(response.body as Map);
      final data = body['data'];
      if (data is Map) {
        setState(() {
          _service = Map<String, dynamic>.from(data);
          _loading = false;
        });
        return;
      }
    }
    setState(() { _loading = false; _error = 'Failed to load service.'; });
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  String _imageUrl(String filename) => '${Environments.imageUrl}$filename';

  List<String> _parseImages(dynamic raw) {
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw.toString()) as List;
      return list.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    } catch (_) {
      return [];
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text(_error!, style: GoogleFonts.dmSans(color: kText2)))
                      : _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      decoration: const BoxDecoration(
        color: kSurface,
        border: Border(bottom: BorderSide(color: kBorderDef, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: kText),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _service != null
                  ? (Map<String, dynamic>.from(_service!).parseString('name') ?? 'Service')
                  : 'Service Detail',
              style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: kText),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (_service != null)
            SizedBox(
              height: 34,
              child: ElevatedButton(
                onPressed: () => Get.toNamed(
                  AppRouter.getEditServiceRoute(),
                  arguments: _service,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBrand,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: Text('Edit', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final svc = _service!;
    final name         = svc.parseString('name') ?? '';
    final cover        = svc.parseString('cover') ?? '';
    final coverDefault = (svc.parseInt('cover_is_default') ?? 1) == 1;
    final duration     = (svc.parseDouble('duration') ?? 0).toInt();
    final price        = (svc.parseDouble('price') ?? 0).toInt();
    final off          = (svc.parseDouble('off') ?? 0).toInt();
    final discount     = (svc.parseDouble('discount') ?? 0).toInt();
    final descriptions = svc.parseString('descriptions') ?? '';
    final extraField   = svc.parseString('extra_field') ?? '';
    final status       = (svc.parseInt('status') ?? 1) == 1;
    final images       = _parseImages(svc['images']);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(kPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cover image
          _buildCoverImage(cover, coverDefault, name),
          const SizedBox(height: 16),

          // Status + category row
          Row(
            children: [
              if (_categoryName.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: kBrandLight,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(_categoryName,
                      style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: kBrand)),
                ),
              if (_categoryName.isNotEmpty) const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: status ? kTealLight : kGrayLight,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  status ? 'Active' : 'Inactive',
                  style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: status ? kTeal : kGray),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Pricing card
          _buildCard(
            child: Column(
              children: [
                _buildInfoRow('Price', '₹$price'),
                if (off > 0 && off < price) ...[
                  const Divider(color: kBorderDef, height: 1),
                  _buildInfoRow('Discounted Price', '₹$off',
                      valueColor: kTeal),
                ],
                if (discount > 0) ...[
                  const Divider(color: kBorderDef, height: 1),
                  _buildInfoRow('Discount', '$discount%'),
                ],
                const Divider(color: kBorderDef, height: 1),
                _buildInfoRow('Duration', '$duration min'),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Description
          if (descriptions.isNotEmpty) ...[
            _buildSectionLabel('DESCRIPTION'),
            _buildCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(descriptions,
                    style: GoogleFonts.dmSans(fontSize: 13, color: kText, height: 1.5)),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Extra field
          if (extraField.isNotEmpty && extraField != 'NA') ...[
            _buildSectionLabel('EXTRA INFO'),
            _buildCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(extraField,
                    style: GoogleFonts.dmSans(fontSize: 13, color: kText, height: 1.5)),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Images gallery
          if (images.isNotEmpty) ...[
            _buildSectionLabel('GALLERY'),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(kRadius),
                  child: Image.network(
                    _imageUrl(images[i]),
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 100,
                      height: 100,
                      color: kGrayLight,
                      child: const Icon(Icons.image_not_supported_outlined, color: kText2),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildCoverImage(String cover, bool isDefault, String name) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(kRadius),
      child: SizedBox(
        height: 200,
        child: !isDefault && cover.isNotEmpty
            ? Image.network(
                _imageUrl(cover),
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _coverFallback(name),
              )
            : _coverFallback(name),
      ),
    );
  }

  Widget _coverFallback(String name) {
    return Container(
      width: double.infinity,
      height: 200,
      color: kGrayLight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🗂️', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text('Default image', style: GoogleFonts.dmSans(fontSize: 12, color: kText2)),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(label,
            style: GoogleFonts.dmSans(
                fontSize: 10, fontWeight: FontWeight.w700,
                color: const Color(0xFFB4B2A9), letterSpacing: 0.9)),
      );

  Widget _buildCard({required Widget child}) => Container(
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(color: kBorderDef, width: 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: child,
      );

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.dmSans(fontSize: 13, color: kText2)),
            Text(value,
                style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? kText)),
          ],
        ),
      );
}

// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:owner/app/backend/parse/onboarding_parse.dart';
import 'package:owner/app/util/json_parser.dart';
import 'package:owner/app/util/tt_colors.dart';
import 'package:owner/app/util/tt_text_styles.dart';
import 'package:owner/app/util/tt_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Simple category model for the dropdown
// ─────────────────────────────────────────────────────────────────────────────

class _Category {
  final String id;
  final String name;
  _Category({required this.id, required this.name});
}

// ─────────────────────────────────────────────────────────────────────────────
// Add Service Screen  (/owner/catalog/add-service)
// ─────────────────────────────────────────────────────────────────────────────

class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen>
    with SingleTickerProviderStateMixin {
  // ── Form controllers ─────────────────────────────────────────────────────────
  final _nameCtrl         = TextEditingController();
  final _durationCtrl     = TextEditingController();
  final _priceCtrl        = TextEditingController();
  final _offCtrl          = TextEditingController();
  final _discountCtrl     = TextEditingController();
  final _extraFieldCtrl   = TextEditingController();
  final _descriptionsCtrl = TextEditingController();

  // ── State ────────────────────────────────────────────────────────────────────
  int _status = 1; // 1 = active, 0 = inactive
  XFile? _coverImage;
  XFile? _serviceImage;

  List<_Category> _categories = [];
  _Category?      _selectedCategory;
  bool _catsLoading = true;
  bool _isLoading   = false;

  // ── Validation errors ────────────────────────────────────────────────────────
  String? _nameError;
  String? _priceError;
  String? _cateError;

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
    _loadCategories();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _nameCtrl.dispose();
    _durationCtrl.dispose();
    _priceCtrl.dispose();
    _offCtrl.dispose();
    _discountCtrl.dispose();
    _extraFieldCtrl.dispose();
    _descriptionsCtrl.dispose();
    super.dispose();
  }

  // ── Load categories for dropdown ─────────────────────────────────────────────

  Future<void> _loadCategories() async {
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
      final cats = raw.whereType<Map>().map((e) {
        final m = Map<String, dynamic>.from(e);
        return _Category(
          id:   m.parseInt('id')?.toString() ?? '',
          name: m.parseString('name') ?? '',
        );
      }).where((c) => c.id.isNotEmpty && c.name.isNotEmpty).toList();

      setState(() {
        _categories  = cats;
        _catsLoading = false;
      });
    } else {
      setState(() => _catsLoading = false);
    }
  }

  // ── Validation ────────────────────────────────────────────────────────────────

  bool _validate() {
    String? nameErr;
    String? priceErr;
    String? cateErr;
    if (_nameCtrl.text.trim().isEmpty)  nameErr  = 'Service name is required';
    if (_priceCtrl.text.trim().isEmpty) priceErr = 'Price is required';
    if (_selectedCategory == null)      cateErr  = 'Please select a category';
    setState(() {
      _nameError  = nameErr;
      _priceError = priceErr;
      _cateError  = cateErr;
    });
    return nameErr == null && priceErr == null && cateErr == null;
  }

  // ── Image picker ──────────────────────────────────────────────────────────────

  Future<void> _pickImage({required bool isCover}) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() {
      if (isCover) {
        _coverImage = picked;
      } else {
        _serviceImage = picked;
      }
    });
  }

  // ── Submit ────────────────────────────────────────────────────────────────────

  Future<void> _handleSubmit() async {
    if (!_validate()) return;
    setState(() => _isLoading = true);

    final parser = Get.find<OnboardingParser>();
    String coverName  = '';
    String imagesName = '';

    if (_coverImage != null) {
      coverName = await parser.uploadSalonPhoto(_coverImage!) ?? '';
    }
    if (_serviceImage != null) {
      imagesName = await parser.uploadSalonPhoto(_serviceImage!) ?? '';
    }

    if (!mounted) return;

    final response = await parser.createService(
      name:         _nameCtrl.text.trim(),
      cateId:       _selectedCategory!.id,
      duration:     _durationCtrl.text.trim(),
      price:        _priceCtrl.text.trim(),
      off:          _offCtrl.text.trim(),
      discount:     _discountCtrl.text.trim(),
      images:       imagesName,
      extraField:   _extraFieldCtrl.text.trim(),
      status:       _status,
      descriptions: _descriptionsCtrl.text.trim(),
      cover:        coverName,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.statusCode == 200 || response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('✓ Service created successfully',
            style: TtTextStyles.toast),
        backgroundColor: TtColors.tealMid,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TtTheme.radiusPill)),
        margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
        duration: const Duration(milliseconds: 2200),
        elevation: 0,
      ));
      Get.back(result: true);
    } else {
      final msg = _extractError(response);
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
  }

  String _extractError(dynamic response) {
    final body = response.body;
    if (body is Map) {
      final msg = body['message'] ?? body['error'];
      if (msg != null) return msg.toString();
      final detail = body['detail'];
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map) {
          return first['msg']?.toString() ?? 'Failed to create service.';
        }
      }
    }
    return 'Failed to create service.';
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
                    padding: const EdgeInsets.all(TtTheme.pagePad),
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

  // ── Header ────────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        color: TtColors.surface,
        border: Border(
            bottom: BorderSide(color: TtColors.borderDef, width: 1.0)),
      ),
      padding: const EdgeInsets.fromLTRB(8, 10, 16, 10),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                size: 16, color: TtColors.text),
            splashRadius: 20,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ADD SERVICE', style: TtTextStyles.stepTag),
              const SizedBox(height: 2),
              Text('New service', style: TtTextStyles.stepTitle),
            ],
          ),
        ],
      ),
    );
  }

  // ── Form ─────────────────────────────────────────────────────────────────────

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Name ────────────────────────────────────────────────────────────────
        _label('SERVICE NAME'),
        const SizedBox(height: TtTheme.labelGap),
        _textField(
          controller: _nameCtrl,
          hint: 'e.g. Classic Fade',
          hasError: _nameError != null,
          onChanged: (_) => setState(() => _nameError = null),
        ),
        if (_nameError != null) _errorText(_nameError!),
        const SizedBox(height: TtTheme.fieldGap),

        // ── Category dropdown ────────────────────────────────────────────────────
        _label('CATEGORY'),
        const SizedBox(height: TtTheme.labelGap),
        _buildCategoryDropdown(),
        if (_cateError != null) _errorText(_cateError!),
        const SizedBox(height: TtTheme.fieldGap),

        // ── Duration + Price row ─────────────────────────────────────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('DURATION (MIN)'),
                  const SizedBox(height: TtTheme.labelGap),
                  _textField(
                    controller: _durationCtrl,
                    hint: '30',
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            const SizedBox(width: TtTheme.inlineGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('PRICE (₹)'),
                  const SizedBox(height: TtTheme.labelGap),
                  _textField(
                    controller: _priceCtrl,
                    hint: '300',
                    keyboardType: TextInputType.number,
                    hasError: _priceError != null,
                    onChanged: (_) => setState(() => _priceError = null),
                  ),
                  if (_priceError != null) _errorText(_priceError!),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: TtTheme.fieldGap),

        // ── Off + Discount row ───────────────────────────────────────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('OFF (%)'),
                  const SizedBox(height: TtTheme.labelGap),
                  _textField(
                    controller: _offCtrl,
                    hint: '10',
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            const SizedBox(width: TtTheme.inlineGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('DISCOUNT (₹)'),
                  const SizedBox(height: TtTheme.labelGap),
                  _textField(
                    controller: _discountCtrl,
                    hint: '50',
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: TtTheme.fieldGap),

        // ── Status ───────────────────────────────────────────────────────────────
        _label('STATUS'),
        const SizedBox(height: TtTheme.labelGap),
        _buildStatusToggle(),
        const SizedBox(height: TtTheme.fieldGap),

        // ── Cover image ──────────────────────────────────────────────────────────
        _label('COVER IMAGE'),
        const SizedBox(height: TtTheme.labelGap),
        _buildImagePicker(
          file: _coverImage,
          placeholder: 'Tap to upload cover image',
          onTap: () => _pickImage(isCover: true),
        ),
        const SizedBox(height: TtTheme.fieldGap),

        // ── Service image ────────────────────────────────────────────────────────
        _label('SERVICE IMAGE'),
        const SizedBox(height: TtTheme.labelGap),
        _buildImagePicker(
          file: _serviceImage,
          placeholder: 'Tap to upload service image',
          onTap: () => _pickImage(isCover: false),
        ),
        const SizedBox(height: TtTheme.fieldGap),

        // ── Extra field ──────────────────────────────────────────────────────────
        _label('EXTRA FIELD'),
        const SizedBox(height: TtTheme.labelGap),
        _textField(
          controller: _extraFieldCtrl,
          hint: 'Any additional info',
        ),
        const SizedBox(height: TtTheme.fieldGap),

        // ── Description ──────────────────────────────────────────────────────────
        _label('DESCRIPTION'),
        const SizedBox(height: TtTheme.labelGap),
        _buildTextArea(),
        const SizedBox(height: TtTheme.fieldGap),

        // ── Submit ───────────────────────────────────────────────────────────────
        _buildSubmitButton(),
        const SizedBox(height: 16),
      ],
    );
  }

  // ── Shared helpers ────────────────────────────────────────────────────────────

  Widget _label(String text) => Text(text, style: TtTextStyles.fieldLabel);

  Widget _errorText(String text) => Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Text(text, style: TtTextStyles.fieldError),
      );

  InputDecoration _inputDeco({
    String? hint,
    bool hasError = false,
  }) {
    final Color border      = hasError ? TtColors.redMid : TtColors.borderDef;
    final Color focusBorder = hasError ? TtColors.redMid : TtColors.brand;
    return InputDecoration(
      filled: true,
      fillColor: TtColors.surface,
      hintText: hint,
      hintStyle: TtTextStyles.inputHint,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        borderSide: BorderSide(color: border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        borderSide: BorderSide(color: focusBorder, width: 1.5),
      ),
      border: InputBorder.none,
    );
  }

  Widget _textField({
    required TextEditingController controller,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    bool hasError = false,
    ValueChanged<String>? onChanged,
  }) {
    return SizedBox(
      height: TtTheme.inputHeight,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: TtTextStyles.inputText,
        onChanged: onChanged,
        decoration: _inputDeco(hint: hint, hasError: hasError),
      ),
    );
  }

  // ── Category dropdown ─────────────────────────────────────────────────────────

  Widget _buildCategoryDropdown() {
    return Container(
      height: TtTheme.inputHeight,
      decoration: BoxDecoration(
        color: TtColors.surface,
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        border: Border.all(
          color: _cateError != null ? TtColors.redMid : TtColors.borderDef,
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: _catsLoading
          ? Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      color: TtColors.brand, strokeWidth: 1.5),
                ),
                const SizedBox(width: 8),
                Text('Loading categories…', style: TtTextStyles.inputHint),
              ],
            )
          : DropdownButtonHideUnderline(
              child: DropdownButton<_Category>(
                value: _selectedCategory,
                isExpanded: true,
                hint: Text('Select a category', style: TtTextStyles.inputHint),
                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                    size: 18, color: TtColors.text2),
                style: TtTextStyles.inputText,
                dropdownColor: TtColors.surface,
                borderRadius: BorderRadius.circular(TtTheme.radiusSm),
                onChanged: (val) => setState(() {
                  _selectedCategory = val;
                  _cateError = null;
                }),
                items: _categories
                    .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c.name, style: TtTextStyles.inputText),
                        ))
                    .toList(),
              ),
            ),
    );
  }

  // ── Status toggle ─────────────────────────────────────────────────────────────

  Widget _buildStatusToggle() {
    return Container(
      height: TtTheme.inputHeight,
      decoration: BoxDecoration(
        color: TtColors.surface,
        border: Border.all(color: TtColors.borderDef, width: 1.5),
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
      ),
      child: Row(
        children: [1, 0].map((s) {
          final bool selected = _status == s;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _status = s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: selected
                      ? (s == 1 ? TtColors.tealLight : TtColors.grayLight)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(TtTheme.radiusSm - 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  s == 1 ? 'Active' : 'Inactive',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected
                        ? (s == 1 ? TtColors.tealMid : TtColors.text2)
                        : TtColors.text2,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Image picker tile ─────────────────────────────────────────────────────────

  Widget _buildImagePicker({
    required XFile? file,
    required String placeholder,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: TtColors.surface,
          border: Border.all(color: TtColors.borderDef, width: 1.5),
          borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        ),
        child: file == null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate_outlined,
                      size: 20, color: TtColors.text2),
                  const SizedBox(width: 8),
                  Text(placeholder, style: TtTextStyles.inputHint),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(TtTheme.radiusSm - 2),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(file.path),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const ColoredBox(color: TtColors.brandLight),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: onTap,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.edit_outlined,
                              size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  // ── Description text area ─────────────────────────────────────────────────────

  Widget _buildTextArea() {
    return TextField(
      controller: _descriptionsCtrl,
      minLines: 3,
      maxLines: 5,
      style: TtTextStyles.inputText,
      decoration: _inputDeco(hint: 'Describe the service…').copyWith(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  // ── Submit button ─────────────────────────────────────────────────────────────

  Widget _buildSubmitButton() {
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
              borderRadius: BorderRadius.circular(TtTheme.radiusMd)),
          padding: EdgeInsets.zero,
          animationDuration: const Duration(milliseconds: 150),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return TtColors.brandDark;
            }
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
            : Text('Create Service →', style: TtTextStyles.ctaLabel),
      ),
    );
  }
}

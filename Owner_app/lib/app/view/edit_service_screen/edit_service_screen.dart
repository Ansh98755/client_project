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

class _Category {
  final String id;
  final String name;
  _Category({required this.id, required this.name});
}

class EditServiceScreen extends StatefulWidget {
  const EditServiceScreen({super.key});

  @override
  State<EditServiceScreen> createState() => _EditServiceScreenState();
}

class _EditServiceScreenState extends State<EditServiceScreen> {
  final _nameCtrl         = TextEditingController();
  final _durationCtrl     = TextEditingController();
  final _priceCtrl        = TextEditingController();
  final _offCtrl          = TextEditingController();
  final _discountCtrl     = TextEditingController();
  final _extraFieldCtrl   = TextEditingController();
  final _descriptionsCtrl = TextEditingController();

  int _status = 1;
  XFile? _coverImage;
  XFile? _serviceImage;

  List<_Category> _categories   = [];
  _Category?      _selectedCategory;
  bool _catsLoading = true;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));
    _prefill();
    _loadCategories();
  }

  void _prefill() {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    _nameCtrl.text         = args.parseString('name') ?? '';
    _durationCtrl.text     = ((args.parseDouble('duration') ?? 0).toInt()).toString();
    _priceCtrl.text        = ((args.parseDouble('price') ?? 0).toInt()).toString();
    _offCtrl.text          = ((args.parseDouble('off') ?? 0).toInt()).toString();
    _discountCtrl.text     = ((args.parseDouble('discount') ?? 0).toInt()).toString();
    _extraFieldCtrl.text   = args.parseString('extra_field') ?? '';
    _descriptionsCtrl.text = args.parseString('descriptions') ?? '';
    _status                = args.parseInt('status') ?? 1;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _durationCtrl.dispose();
    _priceCtrl.dispose();
    _offCtrl.dispose();
    _discountCtrl.dispose();
    _extraFieldCtrl.dispose();
    _descriptionsCtrl.dispose();
    super.dispose();
  }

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

      // Pre-select category matching the service's cate_id
      final args    = Get.arguments as Map<String, dynamic>? ?? {};
      final cateId  = (args.parseDouble('cate_id') ?? 0).toInt().toString();
      _Category? preselected;
      try {
        preselected = cats.firstWhere((c) => c.id == cateId);
      } catch (_) {}

      setState(() {
        _categories       = cats;
        _selectedCategory = preselected;
        _catsLoading      = false;
      });
    } else {
      setState(() => _catsLoading = false);
    }
  }

  Future<void> _pickImage({required bool isCover}) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    setState(() { isCover ? _coverImage = picked : _serviceImage = picked; });
  }

  void _handleSave() {
    // Edit API integration to be done in the future
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Changes saved (edit API coming soon)', style: TtTextStyles.toast),
      backgroundColor: TtColors.tealMid,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TtTheme.radiusPill)),
      margin: const EdgeInsets.only(bottom: 80, left: 60, right: 60),
      duration: const Duration(milliseconds: 2200),
      elevation: 0,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TtColors.bg,
      body: SafeArea(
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
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        color: TtColors.surface,
        border: Border(bottom: BorderSide(color: TtColors.borderDef, width: 1.0)),
      ),
      padding: const EdgeInsets.fromLTRB(8, 10, 16, 10),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: TtColors.text),
            splashRadius: 20,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('EDIT SERVICE', style: TtTextStyles.stepTag),
              const SizedBox(height: 2),
              Text('Update service details', style: TtTextStyles.stepTitle),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('SERVICE NAME'),
        const SizedBox(height: TtTheme.labelGap),
        _textField(controller: _nameCtrl, hint: 'e.g. Classic Fade'),
        const SizedBox(height: TtTheme.fieldGap),

        _label('CATEGORY'),
        const SizedBox(height: TtTheme.labelGap),
        _buildCategoryDropdown(),
        const SizedBox(height: TtTheme.fieldGap),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _label('DURATION (MIN)'),
              const SizedBox(height: TtTheme.labelGap),
              _textField(controller: _durationCtrl, hint: '30', keyboardType: TextInputType.number),
            ])),
            const SizedBox(width: TtTheme.inlineGap),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _label('PRICE (₹)'),
              const SizedBox(height: TtTheme.labelGap),
              _textField(controller: _priceCtrl, hint: '300', keyboardType: TextInputType.number),
            ])),
          ],
        ),
        const SizedBox(height: TtTheme.fieldGap),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _label('OFF (%)'),
              const SizedBox(height: TtTheme.labelGap),
              _textField(controller: _offCtrl, hint: '10', keyboardType: TextInputType.number),
            ])),
            const SizedBox(width: TtTheme.inlineGap),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _label('DISCOUNT (₹)'),
              const SizedBox(height: TtTheme.labelGap),
              _textField(controller: _discountCtrl, hint: '50', keyboardType: TextInputType.number),
            ])),
          ],
        ),
        const SizedBox(height: TtTheme.fieldGap),

        _label('STATUS'),
        const SizedBox(height: TtTheme.labelGap),
        _buildStatusToggle(),
        const SizedBox(height: TtTheme.fieldGap),

        _label('COVER IMAGE'),
        const SizedBox(height: TtTheme.labelGap),
        _buildImagePicker(file: _coverImage, placeholder: 'Tap to replace cover image', onTap: () => _pickImage(isCover: true)),
        const SizedBox(height: TtTheme.fieldGap),

        _label('SERVICE IMAGE'),
        const SizedBox(height: TtTheme.labelGap),
        _buildImagePicker(file: _serviceImage, placeholder: 'Tap to replace service image', onTap: () => _pickImage(isCover: false)),
        const SizedBox(height: TtTheme.fieldGap),

        _label('EXTRA FIELD'),
        const SizedBox(height: TtTheme.labelGap),
        _textField(controller: _extraFieldCtrl, hint: 'Any additional info'),
        const SizedBox(height: TtTheme.fieldGap),

        _label('DESCRIPTION'),
        const SizedBox(height: TtTheme.labelGap),
        _buildTextArea(),
        const SizedBox(height: TtTheme.fieldGap),

        _buildSaveButton(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _label(String text) => Text(text, style: TtTextStyles.fieldLabel);

  InputDecoration _inputDeco({String? hint, bool hasError = false}) {
    final Color border      = hasError ? TtColors.redMid : TtColors.borderDef;
    final Color focusBorder = hasError ? TtColors.redMid : TtColors.brand;
    return InputDecoration(
      filled: true,
      fillColor: TtColors.surface,
      hintText: hint,
      hintStyle: TtTextStyles.inputHint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(TtTheme.radiusSm), borderSide: BorderSide(color: border, width: 1.5)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(TtTheme.radiusSm), borderSide: BorderSide(color: focusBorder, width: 1.5)),
      border: InputBorder.none,
    );
  }

  Widget _textField({required TextEditingController controller, String? hint, TextInputType keyboardType = TextInputType.text, bool hasError = false, ValueChanged<String>? onChanged}) {
    return SizedBox(
      height: TtTheme.inputHeight,
      child: TextField(controller: controller, keyboardType: keyboardType, style: TtTextStyles.inputText, onChanged: onChanged, decoration: _inputDeco(hint: hint, hasError: hasError)),
    );
  }

  Widget _buildCategoryDropdown() {
    return Container(
      height: TtTheme.inputHeight,
      decoration: BoxDecoration(
        color: TtColors.surface,
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        border: Border.all(color: TtColors.borderDef, width: 1.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: _catsLoading
          ? Row(children: [
              const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: TtColors.brand, strokeWidth: 1.5)),
              const SizedBox(width: 8),
              Text('Loading categories…', style: TtTextStyles.inputHint),
            ])
          : DropdownButtonHideUnderline(
              child: DropdownButton<_Category>(
                value: _selectedCategory,
                isExpanded: true,
                hint: Text('Select a category', style: TtTextStyles.inputHint),
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: TtColors.text2),
                style: TtTextStyles.inputText,
                dropdownColor: TtColors.surface,
                borderRadius: BorderRadius.circular(TtTheme.radiusSm),
                onChanged: (val) => setState(() => _selectedCategory = val),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c.name, style: TtTextStyles.inputText))).toList(),
              ),
            ),
    );
  }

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
          final selected = _status == s;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _status = s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: selected ? (s == 1 ? TtColors.tealLight : TtColors.grayLight) : Colors.transparent,
                  borderRadius: BorderRadius.circular(TtTheme.radiusSm - 2),
                ),
                alignment: Alignment.center,
                child: Text(s == 1 ? 'Active' : 'Inactive',
                    style: GoogleFonts.dmSans(fontSize: 13, fontWeight: selected ? FontWeight.w600 : FontWeight.w400, color: selected ? (s == 1 ? TtColors.tealMid : TtColors.text2) : TtColors.text2)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildImagePicker({required XFile? file, required String placeholder, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: TtColors.surface,
          borderRadius: BorderRadius.circular(TtTheme.radiusSm),
          border: Border.all(color: TtColors.borderDef, width: 1.5),
        ),
        child: file != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(TtTheme.radiusSm - 2),
                child: Image.file(File(file.path), width: double.infinity, fit: BoxFit.cover),
              )
            : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.add_photo_alternate_outlined, size: 24, color: TtColors.text2),
                const SizedBox(height: 6),
                Text(placeholder, style: TtTextStyles.inputHint),
              ]),
      ),
    );
  }

  Widget _buildTextArea() {
    return Container(
      decoration: BoxDecoration(
        color: TtColors.surface,
        borderRadius: BorderRadius.circular(TtTheme.radiusSm),
        border: Border.all(color: TtColors.borderDef, width: 1.5),
      ),
      child: TextField(
        controller: _descriptionsCtrl,
        maxLines: 4,
        style: TtTextStyles.inputText,
        decoration: InputDecoration(
          hintText: 'Describe this service…',
          hintStyle: TtTextStyles.inputHint,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: TtTheme.ctaHeight,
      child: ElevatedButton(
        onPressed: _handleSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: TtColors.brand,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TtTheme.radiusMd)),
          padding: EdgeInsets.zero,
        ),
        child: Text('Save Changes', style: TtTextStyles.ctaLabel),
      ),
    );
  }
}

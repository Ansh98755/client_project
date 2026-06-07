import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:owner/app/backend/api/api.dart';
import 'package:owner/app/helper/shared_pref.dart';
import 'package:owner/app/util/constance.dart';
import 'package:owner/app/util/json_parser.dart';

class OnboardingParser {
  final ApiService apiService;
  final SharedPreferencesManager sharedPreferencesManager;

  static const String _kOnboardingStep = 'onboarding_step';
  static const String _kToken          = 'token';

  // Keys used to persist an existing user's snapshot when sendMobileOtp
  // returns a user object instead of an otp_id.
  // Storage service: SharedPreferences (package:shared_preferences).
  static const String _kUserId    = 'onboarding_user_id';
  static const String _kFirstName = 'onboarding_first_name';
  static const String _kMobile    = 'onboarding_mobile';
  static const String _kUid       = 'onboarding_uid';

  OnboardingParser({
    required this.apiService,
    required this.sharedPreferencesManager,
  });

  Future<Response> sendMobileOtp(String mobile, String countryCode) {
    return apiService.postPublic(AppConstants.sendMobileOtp, {
      'mobile': mobile,
      'country_code': countryCode,
    });
  }

  Future<Response> verifyMobileOtp({
    required String mobile,
    required String countryCode,
    required String otp,
    required int otpId,
  }) {
    return apiService.postPublic(AppConstants.verifyMobileOtp, {
      'mobile': mobile,
      'country_code': countryCode,
      'otp': otp,
      'otp_id': otpId,
    });
  }

  Future<Response> registerOwner({
    required String accountType,
    required String firstName,
    required String lastName,
    required String email,
    required String mobile,
    required String countryCode,
    required String password,
  }) {
    return apiService.postPublic(AppConstants.registerOwner, {
      'account_type': accountType,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'mobile': mobile,
      'country_code': countryCode,
      'password': password,
    });
  }

  void saveOnboardingStep(int step) {
    sharedPreferencesManager.putInt(_kOnboardingStep, step);
  }

  int getOnboardingStep() {
    return sharedPreferencesManager.getInt(_kOnboardingStep) ?? 0;
  }

  /// Saves the JWT token returned by registerOwner or sendMobileOtp (existing user).
  void saveToken(String token) {
    sharedPreferencesManager.putString(_kToken, token);
  }

  String getToken() => sharedPreferencesManager.getString(_kToken) ?? '';

  /// Persists an existing user's snapshot returned by sendMobileOtp.
  /// Saves the user's id, first_name, mobile, onboarding_step, and auth token
  /// so that the splash screen can resume at the correct step on next launch.
  void saveExistingUser(Map<String, dynamic> user, {String? token}) {
    final step = user.parseInt('onboarding_step') ?? 0;
    final id   = user.parseInt('id') ?? 0;
    saveOnboardingStep(step);
    sharedPreferencesManager.putInt(_kUserId, id);
    saveUid(id);
    sharedPreferencesManager.putString(_kFirstName, user.parseString('first_name') ?? '');
    sharedPreferencesManager.putString(_kMobile, user.parseString('mobile') ?? '');
    if (token != null && token.isNotEmpty) saveToken(token);
  }

  int?    getSavedUserId()    => sharedPreferencesManager.getInt(_kUserId);
  String? getSavedFirstName() => sharedPreferencesManager.getString(_kFirstName);
  String? getSavedMobile()    => sharedPreferencesManager.getString(_kMobile);

  void    saveUid(int uid)    => sharedPreferencesManager.putInt(_kUid, uid);
  int     getUid()            => sharedPreferencesManager.getInt(_kUid) ?? 0;

  // ── Salon draft — SharedPrefs keys ──────────────────────────────────────────

  static const String _kSalonName        = 'salon_draft_name';
  static const String _kSalonTagline     = 'salon_draft_tagline';
  static const String _kSalonDemographic = 'salon_draft_demographic';
  static const String _kSalonAtShop      = 'salon_draft_at_shop';
  static const String _kSalonHomeService = 'salon_draft_home_service';
  static const String _kSalonAddrLine1   = 'salon_draft_addr1';
  static const String _kSalonAddrLine2   = 'salon_draft_addr2';
  static const String _kSalonCity        = 'salon_draft_city';
  static const String _kSalonPostal      = 'salon_draft_postal';
  static const String _kSalonState       = 'salon_draft_state';
  static const String _kSalonLat         = 'salon_draft_lat';
  static const String _kSalonLng         = 'salon_draft_lng';

  // ── Salon draft — save helpers ───────────────────────────────────────────────

  void saveSalonIdentity({
    required String name,
    required String tagline,
    required String demographic,
    required bool atShop,
    required bool homeService,
  }) {
    sharedPreferencesManager.putString(_kSalonName, name);
    sharedPreferencesManager.putString(_kSalonTagline, tagline);
    sharedPreferencesManager.putString(_kSalonDemographic, demographic);
    sharedPreferencesManager.putBool(_kSalonAtShop, atShop);
    sharedPreferencesManager.putBool(_kSalonHomeService, homeService);
  }

  void saveLocation({
    required String addressLine1,
    required String addressLine2,
    required String city,
    required String postalCode,
    required String state,
    required double lat,
    required double lng,
  }) {
    sharedPreferencesManager.putString(_kSalonAddrLine1, addressLine1);
    sharedPreferencesManager.putString(_kSalonAddrLine2, addressLine2);
    sharedPreferencesManager.putString(_kSalonCity, city);
    sharedPreferencesManager.putString(_kSalonPostal, postalCode);
    sharedPreferencesManager.putString(_kSalonState, state);
    sharedPreferencesManager.putDouble(_kSalonLat, lat);
    sharedPreferencesManager.putDouble(_kSalonLng, lng);
  }

  // ── Salon draft — read helpers ───────────────────────────────────────────────

  String getSalonName()        => sharedPreferencesManager.getString(_kSalonName) ?? '';
  String getSalonTagline()     => sharedPreferencesManager.getString(_kSalonTagline) ?? '';
  String getSalonDemographic() => sharedPreferencesManager.getString(_kSalonDemographic) ?? 'unisex';
  bool   getSalonAtShop()      => sharedPreferencesManager.getBool(_kSalonAtShop);
  bool   getSalonHomeService() => sharedPreferencesManager.getBool(_kSalonHomeService);
  String getSalonAddrLine1()   => sharedPreferencesManager.getString(_kSalonAddrLine1) ?? '';
  String getSalonAddrLine2()   => sharedPreferencesManager.getString(_kSalonAddrLine2) ?? '';
  String getSalonCity()        => sharedPreferencesManager.getString(_kSalonCity) ?? '';
  String getSalonPostal()      => sharedPreferencesManager.getString(_kSalonPostal) ?? '';
  String getSalonState()       => sharedPreferencesManager.getString(_kSalonState) ?? '';
  double getSalonLat()         => sharedPreferencesManager.getDouble(_kSalonLat) ?? 0.0;
  double getSalonLng()         => sharedPreferencesManager.getDouble(_kSalonLng) ?? 0.0;

  String _getToken() => getToken();

  // ── Photo upload ─────────────────────────────────────────────────────────────

  /// Uploads a single photo and returns the image_name from the API response,
  /// or null if the upload fails.
  Future<String?> uploadSalonPhoto(XFile photo) async {
    final response = await apiService.uploadFilesPrivate(
      AppConstants.uploadImage,
      [MultipartBody('image', photo)],
      _getToken(),
    );
    if (response.statusCode == 200 && response.body is Map) {
      final body = Map<String, dynamic>.from(response.body as Map);
      // Try flat key first, then nested under 'data'
      final name = body.parseString('image_name');
      if (name != null && name.isNotEmpty) return name;
      final data = body['data'];
      if (data is Map) {
        return Map<String, dynamic>.from(data).parseString('image_name');
      }
    }
    return null;
  }

  // ── Category APIs ────────────────────────────────────────────────────────────

  Future<Response> getCategories() {
    return apiService.getPrivate(AppConstants.categories, _getToken());
  }

  Future<Response> getAllServices() {
    return apiService.getPrivate(AppConstants.getAllServices, _getToken());
  }

  Future<Response> getServiceById(int id) {
    return apiService.postPrivate(
      AppConstants.getServiceById,
      {'id': id.toString()},
      _getToken(),
    );
  }


  Future<Response> getMyServices() {
    return apiService.getPrivate(AppConstants.getMyServices, _getToken());
  }

  // ── Service APIs ─────────────────────────────────────────────────────────────

  Future<Response> createService({
    required String name,
    required String cateId,
    required String duration,
    required String price,
    required String off,
    required String discount,
    required String images,
    required String extraField,
    required int status,
    required String descriptions,
    required String cover,
  }) {
    return apiService.postPrivate(
      AppConstants.serviceCreate,
      {
        'uid':         getUid(),
        'name':        name,
        'cate_id':     cateId,
        'duration':    duration,
        'price':       price,
        'off':         off,
        'discount':    discount,
        'images':      jsonEncode(images.isNotEmpty ? [images] : ['']),
        'extra_field': extraField,
        'status':      status,
        'descriptions': descriptions,
        'cover':       cover,
      },
      _getToken(),
    );
  }

  // ── Salon registration ───────────────────────────────────────────────────────

  Future<Response> registerSalon({
    required List<String> photoUrls,
    required Map<String, dynamic> schedule,
  }) {
    return apiService.postPrivate(
      AppConstants.registerSalon,
      {
        'uid':                getUid(),
        'name':               getSalonName(),
        'tagline':            getSalonTagline(),
        'target_demographics': getSalonDemographic(),
        'at_shop':            getSalonAtShop(),
        'home_service':       getSalonHomeService(),
        'address_line1':      getSalonAddrLine1(),
        'address_line2':      getSalonAddrLine2(),
        'city':               getSalonCity(),
        'postal_code':        getSalonPostal(),
        'state':              getSalonState(),
        'lat':                getSalonLat().toString(),
        'lng':                getSalonLng().toString(),
        'photos':             photoUrls,
        'schedule':           schedule,
      },
      _getToken(),
    );
  }
}

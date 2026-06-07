/*
  Authors : initappz (Rahul Jograna)
  Website : https://initappz.com/
  App Name : Ultimate Salon Full App Flutter V8
  This App Template Source code is licensed as per the
  terms found in the Website https://initappz.com/license
  Copyright and Good Faith Purchasers © 2025-present initappz.
*/
import 'package:owner/app/backend/models/language_model.dart';
import 'package:owner/app/env.dart';

class AppConstants {
  static String get appName => Environments.appName;
  static const String companyName = Environments.companyName;
  static const int userLogin = 0;
  static const String defaultCurrencyCode = 'USD'; // your currency code in 3 digit
  static const String defaultCurrencySide = 'right'; // default currency position
  static const String defaultCurrencySymbol = '\$'; // default currency symbol
  static const int defaultMakeingOrder = 0; // 0=> from multiple stores // 1 = single store only
  static const String defaultSMSGateway = '1'; // 2 = firebase // 1 = rest
  static const String defaultLanguageApp = 'en';
  // API Routes

  static const String getAppSettings = '/settings/getDefault';
  static const String onLogin = 'auth/login';
  static const String loginWithPhonePassword = '/auth/loginWithPhonePassword';
  static const String verifyPhoneFirebase = '/auth/verifyPhoneForFirebase';
  static const String verifyPhone = '/otp/verifyPhone';
  static const String loginWithMobileToken = '/auth/loginWithMobileOtp';
  static const String openFirebaseVerification = '/auth/firebaseauth?';
  static const String updateFCM = '/profile/update';
  static const String verifyOTP = '/otp/verifyOTP';
  static const String categories = '/category/getAll';
  static const String getSelectedCategories = '/salon/getMySelectedCategory';
  static const String getIndividualCategories = '/individual/getMySavedCategory';
  static const String getSalonById = '/salon/getById';
  static const String getAllCities = '/cities/getAll';
  static const String salonUpdate = '/salon/update';
  static const String updateIndividual = '/individual/update';
  static const String uploadImage = '/uploadImage';
  static const String getAllProductsCate = '/product_categories/getActive';
  static const String getSubCateById = '/product_sub_categories/getFromCateId';
  static const String createProducts = '/products/create';
  static const String getProductWFreelancer = '/products/getWithFreelancers';
  static const String destroyProduct = '/products/destroy';
  static const String updateProduct = '/products/update';
  static const String getProductById = '/products/getById';
  static const String createTimeSlot = '/timeslots/create';
  static const String getTimeSlotById = '/timeslots/getByUid';
  static const String getSlotInfoById = '/timeslots/getById';
  static const String updateSlot = '/timeslots/update';
  static const String destroyTimeSlot = '/timeslots/destroy';
  static const String serviceCreate = '/freelancer_services/create';
  static const String getAllServices = '/freelancer_services/getAll';
  static const String getServiceById = '/freelancer_services/getById';
  static const String getMyServices = '/freelancer_services/getMyServices';
  static const String getServiceByID = '/freelancer_services/getServiceById';
  static const String updateService = '/freelancer_services/update';
  static const String servicesDestroy = '/freelancer_services/destroy';
  static const String createSpecialist = '/specialist/create';
  static const String getBySalonId = '/specialist/getBySalonID';
  static const String getById = '/specialist/getById';
  static const String updateSalon = '/specialist/update';
  static const String destroySalon = '/specialist/destroy';
  static const String createPackages = '/packages/create';
  static const String getPackagesBySalonId = '/packages/getBySalonID';
  static const String getPackagesById = '/packages/getPackageById';
  static const String packagesUpdate = '/packages/update';
  static const String packagesDestroy = '/packages/destroy';
  static const String getIndividualById = '/individual/getIndividualInfo';
  static const String pageContent = '/pages/getContent';
  static const String getSalonAppointmentsList = '/appoinments/getSalonList';
  static const String getIndividualAppointmentsList = '/appoinments/getIndividualList';
  static const String getIndividualOrdersList = '/product_order/getIndividualOrders';
  static const String getSalonOrdersList = '/product_order/getSalonOrders';
  static const String getStats = '/appointments/getStats';
  static const String getMonthsStats = '/appointments/getMonthsStats';
  static const String getAllStats = '/appointments/getAllStats';

  static const String getStatsProducts = '/product_order/getStats';
  static const String getMonthsStatsProducts = '/product_order/getMonthsStats';
  static const String getAllStatsProducts = '/product_order/getAllStats';
  static const String calendarView = '/appointments/calendarView';
  static const String getByDate = '/appointments/getByDate';
  static const String resetWithEmail = '/auth/verifyEmailForReset';
  static const String verifyOTPForReset = '/otp/verifyOTPReset';
  static const String saveaContacts = '/contacts/create';
  static const String sendMailToAdmin = '/sendMailToAdmin';
  static const String updatePasswordWithToken = '/password/updateUserPasswordWithEmail';
  static const String getChatConversionList = '/chats/getChatListBUid';
  static const String getChatRooms = '/chats/getChatRooms';
  static const String createChatRooms = '/chats/createChatRooms';
  static const String getChatList = '/chats/getById';
  static const String sendMessage = '/chats/sendMessage';
  static const String sendNotification = '/notification/sendNotificationUID';
  static const String getAppointmnetsDetails = '/appoinments/getInfoOwner';
  static const String updateAppointments = '/appoinments/update';
  static const String getProductOrderInfo = '/product_order/getInfoOwner';
  static const String updateProductOrder = '/product_order/update';
  static const String getAppointmentInvoice = '/appointments/orderInvoice?id=';
  static const String getProductOrderInvoice = '/product_order/orderInvoice?id=';
  static const String logout = '/profile/logout';

  static const String verifyEmail = '/auth/verifyEmail';
  static const String verifyPhoneRegister = '/auth/verifyPhone';
  static const String verifyOTPEmail = '/otp/verifyOTP';
  static const String getHomeCities = '/cities/getActiveCities';
  static const String checkPhoneExist = '/auth/checkPhoneExist';
  static const String saveMyRequest = '/register_request/save';
  static const String getMyReviews = '/owner_reviews/getMyReviews';
  static const String getActiveCategories = '/category/getPublic';
  static const String sendMobileOtp = 'auth/sendMobileOtp';
  static const String verifyMobileOtp = 'auth/verifyMobileOtp';
  static const String registerOwner = 'auth/registerOwner';
  static const String registerSalon   = 'salon/register';

  // API Routes

  static List<LanguageModel> languages = [
    LanguageModel(imageUrl: '', languageName: 'English', countryCode: 'US', languageCode: 'en'),
    LanguageModel(imageUrl: '', languageName: 'عربي', countryCode: 'AE', languageCode: 'ar'),
    LanguageModel(imageUrl: '', languageName: 'हिन्दी', countryCode: 'IN', languageCode: 'hi'),
    LanguageModel(imageUrl: '', languageName: 'Español', countryCode: 'De', languageCode: 'es')
  ];
}

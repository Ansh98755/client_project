/*
  Authors : initappz (Rahul Jograna)
  Website : https://initappz.com/
  App Name : Ultimate Salon Full App Flutter V8
  This App Template Source code is licensed as per the
  terms found in the Website https://initappz.com/license
  Copyright and Good Faith Purchasers © 2025-present initappz.
*/
import 'package:get/get.dart';
import 'package:owner/app/backend/binding/add_services_binding.dart';
import 'package:owner/app/backend/binding/add_slot_binding.dart';
import 'package:owner/app/backend/binding/add_timing_binding.dart';
import 'package:owner/app/backend/binding/analytics_binding.dart';
import 'package:owner/app/backend/binding/cities_categories_binding.dart';
import 'package:owner/app/backend/binding/firebase_binding.dart';
import 'package:owner/app/backend/binding/individual_categories_binding.dart';
import 'package:owner/app/backend/binding/individual_cities_binding.dart';
import 'package:owner/app/backend/binding/individual_profile_binding.dart';
import 'package:owner/app/backend/binding/packages_specialist_binding.dart';
import 'package:owner/app/backend/binding/product_order_details_binding.dart';
import 'package:owner/app/backend/binding/register_categories_binding.dart';
import 'package:owner/app/backend/binding/salon_categories_binding.dart';
import 'package:owner/app/backend/binding/add_packages_binding.dart';
import 'package:owner/app/backend/binding/add_stylist_binding.dart';
import 'package:owner/app/backend/binding/app_pages_binding.dart';
import 'package:owner/app/backend/binding/appointment_binding.dart';
import 'package:owner/app/backend/binding/calendar_binding.dart';
import 'package:owner/app/backend/binding/chat_binding.dart';
import 'package:owner/app/backend/binding/contact_us_binding.dart';
import 'package:owner/app/backend/binding/create_products_binding.dart';
import 'package:owner/app/backend/binding/profile_categories_binding.dart';
import 'package:owner/app/backend/binding/gallary_binding.dart';
import 'package:owner/app/backend/binding/history_binding.dart';
import 'package:owner/app/backend/binding/inbox_binding.dart';
import 'package:owner/app/backend/binding/languages_binding.dart';
import 'package:owner/app/backend/binding/login_binding.dart';
import 'package:owner/app/backend/binding/order_details_binding.dart';
import 'package:owner/app/backend/binding/packages_binding.dart';
import 'package:owner/app/backend/binding/products_binding.dart';
import 'package:owner/app/backend/binding/profile_binding.dart';
import 'package:owner/app/backend/binding/review_binding.dart';
import 'package:owner/app/backend/binding/packages_categories_binding.dart';
import 'package:owner/app/backend/binding/services_binding.dart';
import 'package:owner/app/backend/binding/services_categories_binding.dart';
import 'package:owner/app/backend/binding/slot_binding.dart';
import 'package:owner/app/backend/binding/splash_binding.dart';
import 'package:owner/app/backend/binding/stylist_categories_binding.dart';
import 'package:owner/app/backend/binding/shop_categories_binding.dart';
import 'package:owner/app/backend/binding/shop_subcategories_binding.dart';
import 'package:owner/app/backend/binding/stylist_binding.dart';
import 'package:owner/app/backend/binding/tabs_binding.dart';
import 'package:owner/app/backend/binding/verify_binding.dart';
import 'package:owner/app/view/add_services.dart';
import 'package:owner/app/view/add_slot.dart';
import 'package:owner/app/view/add_timing.dart';
import 'package:owner/app/view/analytics.dart';
import 'package:owner/app/view/cities_categories.dart';
import 'package:owner/app/view/error.dart';
import 'package:owner/app/view/firebase.dart';
import 'package:owner/app/view/individual_categories.dart';
import 'package:owner/app/view/individual_cities.dart';
import 'package:owner/app/view/individual_profile.dart';
import 'package:owner/app/view/packages_specialist.dart';
import 'package:owner/app/view/product_order_details.dart';
import 'package:owner/app/view/register_categories.dart';
import 'package:owner/app/view/salon_categories.dart';
import 'package:owner/app/view/add_packages.dart';
import 'package:owner/app/view/add_stylist.dart';
import 'package:owner/app/view/app_pages.dart';
import 'package:owner/app/view/appointment.dart';
import 'package:owner/app/view/calendar.dart';
import 'package:owner/app/view/chat.dart';
import 'package:owner/app/view/contact_us.dart';
import 'package:owner/app/view/create_product.dart';
import 'package:owner/app/view/profile_categories.dart';
import 'package:owner/app/view/gallary.dart';
import 'package:owner/app/view/history.dart';
import 'package:owner/app/view/inbox.dart';
import 'package:owner/app/view/languages.dart';
import 'package:owner/app/view/login.dart';
import 'package:owner/app/view/order_details.dart';
import 'package:owner/app/view/packages.dart';
import 'package:owner/app/view/products.dart';
import 'package:owner/app/view/profile.dart';
import 'package:owner/app/view/review.dart' as legacy_review;
import 'package:owner/app/view/packages_categories.dart';
import 'package:owner/app/view/service_categories.dart';
import 'package:owner/app/view/services.dart';
import 'package:owner/app/view/slot.dart';
import 'package:owner/app/view/splash.dart';
import 'package:owner/app/view/stylist_categories.dart';
import 'package:owner/app/view/shop_categories.dart';
import 'package:owner/app/view/shop_subcategories.dart';
import 'package:owner/app/view/account_creation_screen/account_creation_screen.dart';
import 'package:owner/app/view/account_type_screen/account_type_screen.dart';
import 'package:owner/app/view/business_identity_screen/business_identity_screen.dart';
import 'package:owner/app/view/location_map_screen/location_map_screen.dart';
import 'package:owner/app/view/shop_images_screen/shop_images_screen.dart';
import 'package:owner/app/view/operating_hours_screen/operating_hours_screen.dart';
import 'package:owner/app/view/review_screen/review_screen.dart';
import 'package:owner/app/view/verification_pending_screen/verification_pending_screen.dart';
import 'package:owner/app/view/owner_dashboard_screen/owner_dashboard_screen.dart';
import 'package:owner/app/view/catalog_screen/catalog_screen.dart';
import 'package:owner/app/view/add_service_screen/add_service_screen.dart';
import 'package:owner/app/view/staff_list_screen/staff_list_screen.dart';
import 'package:owner/app/view/add_staff_screen/add_staff_screen.dart';
import 'package:owner/app/view/wallet_screen/wallet_screen.dart';
import 'package:owner/app/view/otp_verification_screen/otp_verification_screen.dart';
import 'package:owner/app/view/signin_screen/signin_screen.dart';
import 'package:owner/app/view/service_detail_screen/service_detail_screen.dart';
import 'package:owner/app/view/edit_service_screen/edit_service_screen.dart';
import 'package:owner/app/view/stylist.dart';
import 'package:owner/app/view/tabs.dart';
import 'package:owner/app/view/verify.dart';

class AppRouter {
  static const String initial = '/';
  static const String loginRoutes = '/login';
  static const String otpVerifyRoutes = '/onboarding/otp-verify';
  static const String accountTypeRoutes = '/onboarding/account-type';
  static const String businessIdentityRoutes = '/onboarding/business-identity';
  static const String locationMapRoutes = '/onboarding/location-map';
  static const String shopImagesRoutes        = '/onboarding/shop-images';
  static const String operatingHoursRoutes    = '/onboarding/operating-hours';
  static const String reviewRoutes2           = '/onboarding/review';
  static const String verificationPendingRoutes = '/onboarding/verification-pending';
  static const String ownerDashboardRoutes    = '/owner/dashboard';
  static const String ownerCatalogRoutes      = '/owner/catalog';
  static const String addServiceRoutes        = '/owner/catalog/add-service';
  static const String serviceDetailRoutes     = '/owner/catalog/service-detail';
  static const String editServiceRoutes       = '/owner/catalog/edit-service';
  static const String ownerStaffRoutes        = '/owner/staff';
  static const String addStaffRoutes2         = '/owner/staff/add';
  static const String ownerWalletRoutes       = '/owner/wallet';
  static const String signinRoutes = '/owner/signin';
  static const String verifyRoutes = '/verify';
  static const String signUpRoutes = '/signup';
  static const String tabRoutes = '/tabs';
  static const String appointmentRoutes = '/appointment';
  static const String calendarRoutes = '/calendar';
  static const String inboxRoutes = '/inbox';
  static const String profileRoutes = '/profile';
  static const String orderDetailsRoutes = '/order_details';
  static const String chatRoutes = '/chat';
  static const String historyRoutes = '/history';
  static const String stylistRoutes = '/stylist';
  static const String addStylistRoutes = '/add_stylist';
  static const String stylistCategoriesRoutes = '/select_stylist';
  static const String profileCategoriesRoutes = '/profile_categories';
  static const String addTimingRoutes = '/timing';
  static const String gallaryRoutes = '/gallary';
  static const String reviewRoutes = '/review';
  static const String languagesRoutes = '/languages';
  static const String contactUsRoutes = '/contact_us';
  static const String appPagesRoutes = '/app_pages';
  static const String packagesRoutes = '/packages';
  static const String addPackagesRoutes = '/add_packages';
  static const String packagesCategoriesRoutes = '/select_packages';
  static const String productsRoutes = '/products';
  static const String createProductsRoutes = '/create_products';
  static const String shopCategoriesRoutes = '/shop_categories';
  static const String shopSubCategoriesRoutes = '/shop_subcategories';
  static const String salonCategoriesRoutes = '/salon_categories';
  static const String citiesCategoriesRoutes = '/select_cities';
  static const String slotRoutes = '/slot';
  static const String addSlotRoutes = '/add_slot';
  static const String servicesRoutes = '/services';
  static const String addServicesRoutes = '/add_services';
  static const String servicesCategoriesRoutes = '/services_categories';
  static const String packagesSpecialistRoutes = '/packages_specialist';
  static const String individualProfileRoutes = '/individual_profile';
  static const String individualProfileCategoriesRoutes = '/individual_profile_categories';
  static const String individualCitiesRoutes = '/individual_cities';
  static const String errorRoutes = '/error';
  static const String splash = '/splash';
  static const String analyticsRoutes = '/analytics';
  static const String firebaseRoutes = '/firebase_auth';
  static const String productOrderDetailsRoutes = '/product_order_details';
  static const String registerCategoriesRoutes = '/register_categories';

  static String getInitialRoute() => initial;
  static String getLoginRoute() => loginRoutes;
  static String getOtpVerifyRoute() => otpVerifyRoutes;
  static String getAccountTypeRoute() => accountTypeRoutes;
  static String getBusinessIdentityRoute() => businessIdentityRoutes;
  static String getLocationMapRoute() => locationMapRoutes;
  static String getShopImagesRoute()          => shopImagesRoutes;
  static String getOperatingHoursRoute()      => operatingHoursRoutes;
  static String getReviewRoute2()             => reviewRoutes2;
  static String getVerificationPendingRoute() => verificationPendingRoutes;
  static String getOwnerDashboardRoute()      => ownerDashboardRoutes;
  static String getOwnerCatalogRoute()        => ownerCatalogRoutes;
  static String getAddServiceRoute()          => addServiceRoutes;
  static String getServiceDetailRoute()       => serviceDetailRoutes;
  static String getEditServiceRoute()         => editServiceRoutes;
  static String getOwnerStaffRoute()          => ownerStaffRoutes;
  static String getAddStaffRoute2()           => addStaffRoutes2;
  static String getOwnerWalletRoute()         => ownerWalletRoutes;
  static String getSigninRoute() => signinRoutes;
  static String getVerifyRoute() => verifyRoutes;
  static String getSignUpRoute() => signUpRoutes;
  static String getTabRoute() => tabRoutes;
  static String getAppointmentRoute() => appointmentRoutes;
  static String getCalendarRoute() => calendarRoutes;
  static String getInboxRoute() => inboxRoutes;
  static String getProfileRoute() => profileRoutes;
  static String getOrderDetailsRoute() => orderDetailsRoutes;
  static String getChatRoute() => chatRoutes;
  static String getHistoryRoute() => historyRoutes;
  static String getStylistRoute() => stylistRoutes;
  static String getAddStylistRoute() => addStylistRoutes;
  static String getStylistCategoriesRoute() => stylistCategoriesRoutes;
  static String getProfileCategoriesRoute() => profileCategoriesRoutes;
  static String getAddTimingRoute() => addTimingRoutes;
  static String getGallaryRoute() => gallaryRoutes;
  static String getReviewRoute() => reviewRoutes;
  static String getLanguagesRoute() => languagesRoutes;
  static String getContactUsRoute() => contactUsRoutes;
  static String getAppPagesRoute() => appPagesRoutes;
  static String getPackagesRoute() => packagesRoutes;
  static String getAddPackagesRoute() => addPackagesRoutes;
  static String getPackagesCategoriesRoute() => packagesCategoriesRoutes;
  static String getProductsRoute() => productsRoutes;
  static String getCreateProductsRoute() => createProductsRoutes;
  static String getShopCategoriesRoute() => shopCategoriesRoutes;
  static String getShopSubCategoriesRoute() => shopSubCategoriesRoutes;
  static String getSalonCategoriesRoute() => salonCategoriesRoutes;
  static String getCitiesCategoriesRoute() => citiesCategoriesRoutes;
  static String getSlotRoute() => slotRoutes;
  static String getAddSlotRoute() => addSlotRoutes;
  static String getServicesRoute() => servicesRoutes;
  static String getAddServicesRoute() => addServicesRoutes;
  static String getServicesCategoriesRoute() => servicesCategoriesRoutes;
  static String getPackagesSpecialistRoute() => packagesSpecialistRoutes;
  static String getIndividualProfileRoute() => individualProfileRoutes;
  static String getIndividualProfileCategoriesRoute() => individualProfileCategoriesRoutes;
  static String getIndividualCitiesRoute() => individualCitiesRoutes;
  static String getErrorRoutes() => errorRoutes;
  static String getSplashRoutes() => splash;
  static String getAnalyticsRoutes() => analyticsRoutes;
  static String getFirebaseAuthRoutes() => firebaseRoutes;
  static String getProductOrderDetailsRoutes() => productOrderDetailsRoutes;
  static String getRegisterCategoriesRoutes() => registerCategoriesRoutes;

  /// Maps an onboarding_step value (from the API / SharedPreferences) to the
  /// correct screen route.  Step semantics:
  ///   0–2 → account-creation (no progress saved yet)
  ///   3   → business-identity
  ///   4   → location-map
  ///   5   → shop-images
  ///   6   → operating-hours
  ///   7   → review
  ///   8+  → verification-pending
  static String routeForOnboardingStep(int step) {
    if (step >= 8) return ownerDashboardRoutes;
    if (step >= 7) return reviewRoutes2;
    if (step >= 6) return operatingHoursRoutes;
    if (step >= 5) return shopImagesRoutes;
    if (step >= 4) return locationMapRoutes;
    if (step >= 3) return businessIdentityRoutes;
    return initial;
  }

  static List<GetPage> routes = [
    GetPage(name: initial, page: () => const AccountCreationScreen()),
    GetPage(name: otpVerifyRoutes, page: () => const OtpVerificationScreen()),
    GetPage(name: accountTypeRoutes, page: () => const AccountTypeScreen()),
    GetPage(name: businessIdentityRoutes, page: () => const BusinessIdentityScreen()),
    GetPage(name: locationMapRoutes,           page: () => const LocationMapScreen()),
    GetPage(name: shopImagesRoutes,            page: () => const ShopImagesScreen()),
    GetPage(name: operatingHoursRoutes,        page: () => const OperatingHoursScreen()),
    GetPage(name: reviewRoutes2,               page: () => const ReviewScreen()),
    GetPage(name: verificationPendingRoutes,   page: () => const VerificationPendingScreen()),
    GetPage(name: ownerDashboardRoutes,        page: () => const OwnerDashboardScreen()),
    GetPage(name: ownerCatalogRoutes,          page: () => const CatalogScreen()),
    GetPage(name: addServiceRoutes,            page: () => const AddServiceScreen()),
    GetPage(name: serviceDetailRoutes,         page: () => const ServiceDetailScreen()),
    GetPage(name: editServiceRoutes,           page: () => const EditServiceScreen()),
    GetPage(name: ownerStaffRoutes,            page: () => const StaffListScreen()),
    GetPage(name: addStaffRoutes2,             page: () => const AddStaffScreen()),
    GetPage(name: ownerWalletRoutes,           page: () => const WalletScreen()),
    GetPage(name: signinRoutes, page: () => const SignInScreen(), binding: LoginBinding()),
    GetPage(name: loginRoutes, page: () => const LoginScreen(), binding: LoginBinding()),
    GetPage(name: verifyRoutes, page: () => const VerifyScreen(), binding: VerifyBinding()),
    GetPage(name: signUpRoutes, page: () => const AccountCreationScreen()),
    GetPage(name: tabRoutes, page: () => const TabScreen(), binding: TabsBinding()),
    GetPage(name: appointmentRoutes, page: () => const AppointmentScreen(), binding: AppointmentBinding()),
    GetPage(name: calendarRoutes, page: () => const CalendarScreen(), binding: CalendarsBinding()),
    GetPage(name: inboxRoutes, page: () => const InboxScreen(), binding: InboxBinding()),
    GetPage(name: profileRoutes, page: () => const ProfileScreen(), binding: ProfileBinding()),
    GetPage(name: orderDetailsRoutes, page: () => const OrderDetailsScreen(), binding: OrderDetailsBinding()),
    GetPage(name: chatRoutes, page: () => const ChatScreen(), binding: ChatBinding()),
    GetPage(name: historyRoutes, page: () => const HistoryScreen(), binding: HistoryBinding()),
    GetPage(name: stylistRoutes, page: () => const StylistScreen(), binding: StylistBinding()),
    GetPage(name: addStylistRoutes, page: () => const AddStylistScreen(), binding: AddStylistBinding()),
    GetPage(name: stylistCategoriesRoutes, page: () => const StylistCategoriesScreen(), binding: StylistCategoriesBinding()),
    GetPage(name: profileCategoriesRoutes, page: () => const ProfileCategoriesScreen(), binding: ProfileCategoriesBinding()),
    GetPage(name: addTimingRoutes, page: () => const AddTimingScreen(), binding: AddTimingBinding(), fullscreenDialog: true),
    GetPage(name: gallaryRoutes, page: () => const GallaryScreen(), binding: GallaryBinding()),
    GetPage(name: reviewRoutes, page: () => const legacy_review.ReviewScreen(), binding: ReviewBinding()),
    GetPage(name: reviewRoutes, page: () => const legacy_review.ReviewScreen(), binding: ReviewBinding()),
    GetPage(name: languagesRoutes, page: () => const LanguagesScreen(), binding: LanguagesBinding()),
    GetPage(name: contactUsRoutes, page: () => const ContactUsScreen(), binding: ContactUsBinding()),
    GetPage(name: appPagesRoutes, page: () => const AppPagesScreen(), binding: AppPagesBinding()),
    GetPage(name: packagesRoutes, page: () => const PackagesScreen(), binding: PackagesBinding()),
    GetPage(name: addPackagesRoutes, page: () => const AddPackagesScreen(), binding: AddPackagesBinding()),
    GetPage(name: packagesCategoriesRoutes, page: () => const PackagesCategoriesScreen(), binding: PackagesCategoriesBinding()),
    GetPage(name: productsRoutes, page: () => const ProductsScreen(), binding: ProductsBinding()),
    GetPage(name: createProductsRoutes, page: () => const CreateProductsScreen(), binding: CretaeProductsBinding()),
    GetPage(name: shopCategoriesRoutes, page: () => const ShopCategoriesScreen(), binding: ShopCategoriesBinding()),
    GetPage(name: shopSubCategoriesRoutes, page: () => const ShopSubCategoriesScreen(), binding: ShopSubCategoriesBinding()),
    GetPage(name: salonCategoriesRoutes, page: () => const SalonCategoriesScreen(), binding: SalonCategoriesBinding()),
    GetPage(name: citiesCategoriesRoutes, page: () => const CitiesCategoriesScreen(), binding: CitiesCategoriesBinding()),
    GetPage(name: slotRoutes, page: () => const SlotScreen(), binding: SlotBinding()),
    GetPage(name: addSlotRoutes, page: () => const AddSlotScreen(), binding: AddSlotBinding()),
    GetPage(name: addServicesRoutes, page: () => const AddServicesScreen(), binding: AddServicesBinding()),
    GetPage(name: servicesRoutes, page: () => const ServicesScreen(), binding: ServicesBinding()),
    GetPage(name: servicesCategoriesRoutes, page: () => const ServiceCategoriesScreen(), binding: ServicesCategoriesBinding()),
    GetPage(name: packagesSpecialistRoutes, page: () => const PackagesSpecialistScreen(), binding: PackagesSpecialistBinding()),
    GetPage(name: individualProfileRoutes, page: () => const IndividualProfileScreen(), binding: IndividualProfileBinding()),
    GetPage(name: individualProfileCategoriesRoutes, page: () => const IndividualCategoriesScreen(), binding: IndividualProfileCategoriesBinding()),
    GetPage(name: individualCitiesRoutes, page: () => const IndividualCitiesScreen(), binding: IndividualCitiesBinding()),
    GetPage(name: errorRoutes, page: () => const ErrorScreen()),
    GetPage(name: splash, page: () => const SplashScreen(), binding: SplashBinding()),
    GetPage(name: analyticsRoutes, page: () => const AnalyticScreen(), binding: AnalyticsBinding()),
    GetPage(name: firebaseRoutes, page: () => const FirebaseVerificationScreen(), binding: FirebaseBinding(), fullscreenDialog: true),
    GetPage(name: productOrderDetailsRoutes, page: () => const ProductOrderDetailScreen(), binding: ProductOrderDetailsBinding()),
    GetPage(name: registerCategoriesRoutes, page: () => const RegisterCategoryScreen(), binding: RegisterCategoriesBinding(), fullscreenDialog: true)
  ];
}

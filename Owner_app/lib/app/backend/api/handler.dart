import 'package:get/get.dart';
import 'package:owner/app/util/toast.dart';

class ApiChecker {
  static void checkApi(Response response) {
    switch (response.statusCode) {
      case 401:
        showToast('Session expired. Please log in again.'.tr);
        break;
      case 403:
        showToast('You do not have permission to perform this action.'.tr);
        break;
      case 404:
        showToast('The requested resource was not found.'.tr);
        break;
      case 500:
      case 502:
      case 503:
        showToast('Server error. Please try again later.'.tr);
        break;
      case 0:
      case 1:
        showToast('No internet connection.'.tr);
        break;
      default:
        final msg = response.statusText;
        showToast(msg != null && msg.isNotEmpty ? msg.tr : 'Something went wrong.'.tr);
    }
  }
}


import '../../util/api_services.dart';
import '../../util/app_constants.dart';
import '../model/response/custom_libarary_detail_model.dart';
import '../model/response/custom_library_model.dart';

class LibraryRepo {
  Future<customlibrary?> getLibraryList() async {
    try {
      Uri url = Uri.parse('${AppConstants.BASE_URL}/api/library-list');

      final response = await apiBaseHelper.getAPICall(url);

      return customlibrary.fromJson(response);
    } catch (e) {
      print("📕 Error fetching library list: $e");
      return null;
    }
  } Future<customlibraryDetail?> getLibraryDetailList(dynamic id) async {
    try {
      Uri url = Uri.parse('${AppConstants.BASE_URL}/api/library-details/$id');
      final response = await apiBaseHelper.getAPICall(url);

      print('📕 Raw response: $response');

      if (response is Map<String, dynamic>) {
        return customlibraryDetail.fromJson(response);
      } else {
        print("⚠️ Response is not a valid JSON object");
        return null;
      }
    } catch (e) {
      print("📕 Error fetching library list: $e");
      return null;
    }
  }

}

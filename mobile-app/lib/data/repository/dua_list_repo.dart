import 'package:get/get_connect/http/src/response/response.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:deenverse/data/api/api_client.dart';
import 'package:deenverse/util/app_constants.dart';

class DuaRepo {
  ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  DuaRepo({required this.sharedPreferences, required this.apiClient});

  // Future<Response> getDuaListRepo(dynamic id) async {
  //   return await apiClient.getData(AppConstants.DUA_LIST);
  // }
  Future<Response> getDuaListRepo(dynamic id) async {
    return await apiClient.getData('${AppConstants.DUA_LIST}/$id');
  }

  Future<Response> getDuaCategoryListRepo() async {
    return await apiClient.getData(AppConstants.DUA_CATEGORY_LIST);
  }

  Future<Response> getDuaDetailsRepo(duaId) async {
    return await apiClient.getData(AppConstants.DUA_DETAILES + duaId);
  }
}

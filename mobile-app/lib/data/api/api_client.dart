// ignore_for_file: library_prefixes, empty_catches

import 'dart:convert';

import 'package:deenverse/data/model/response/error_response_model.dart';
import 'package:deenverse/helper/auth_service.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as Http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient extends GetxService {
  final String appBaseUrl;
  final SharedPreferences sharedPreferences;
  static const String noInternetMessage =
      'Connection to API server failed due to internet connection';
  final int timeoutInSeconds = 120;
  final Map<String, String> _mainHeaders = {
    'Content-Type': 'application/json; charset=UTF-8'
  };

  ApiClient({required this.appBaseUrl, required this.sharedPreferences});

  /// Update Authorization header at runtime. Controllers call this to set token.
  void updateHeader(String token) {
    if (token.isNotEmpty) {
      _mainHeaders['Authorization'] = 'Bearer $token';
      // ensure accept is present for multipart / other APIs if needed
      _mainHeaders['Accept'] = 'application/json';
    } else {
      _mainHeaders.remove('Authorization');
    }
  }

  Future<Response> getData(String uri,
      {Map<String, dynamic>? query, Map<String, String>? headers}) async {
    try {
      print('====> API 1');

      if (kDebugMode) {
        print(appBaseUrl + uri);
      }

      Http.Response response0 = await Http.get(
        Uri.parse(appBaseUrl + uri),
        headers: headers ?? _mainHeaders,
      ).timeout(Duration(seconds: timeoutInSeconds));
      print('====> API 2');

      if (kDebugMode) {
        print(response0.statusCode);
      }
      Response response = handleResponse(response0);

      if (kDebugMode) {
        print(
            '====> API Response: [${response.statusCode}] $uri\n${response.body}');
      }

      return response;
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> postData(String uri, dynamic body,
      {Map<String, String>? headers}) async {
    print("headrrr ${headers}");
    try {
      if (kDebugMode) {
        print('====> API Body: $body');
        print(appBaseUrl + uri);
      }

      Http.Response response0 = await Http.post(
        Uri.parse(appBaseUrl + uri),
        body: jsonEncode(body),
        headers: headers ?? _mainHeaders,
      ).timeout(Duration(seconds: timeoutInSeconds));
      Response response = handleResponse(response0);
      if (kDebugMode) {
        print(response.body);
      }

      if (kDebugMode) {
        print(
            '====> API Response: [${response.statusCode}] $uri\n${response.body}');
      }

      return response;
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> putData(String uri, dynamic body,
      {Map<String, String>? headers}) async {
    try {
      if (kDebugMode) {
        print('====> API Body: $body');
      }

      Http.Response response0 = await Http.put(
        Uri.parse(appBaseUrl + uri),
        body: jsonEncode(body),
        headers: headers ?? _mainHeaders,
      ).timeout(Duration(seconds: timeoutInSeconds));
      Response response = handleResponse(response0);

      if (kDebugMode) {
        print(
            '====> API Response: [${response.statusCode}] $uri\n${response.body}');
      }

      return response;
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> deleteData(String uri,
      {Map<String, String>? headers}) async {
    try {
      Http.Response response0 = await Http.delete(
        Uri.parse(appBaseUrl + uri),
        headers: headers ?? _mainHeaders,
      ).timeout(Duration(seconds: timeoutInSeconds));
      Response response = handleResponse(response0);

      if (kDebugMode) {
        print(
            '====> API Response: [${response.statusCode}] $uri\n${response.body}');
      }

      return response;
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Response handleResponse(Http.Response response) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (e) {}

    // ── Auto-logout on 401 / 403 Unauthorized ──────────────────────────────
    if (response.statusCode == 401 || response.statusCode == 403) {
      debugPrint(
          '[ApiClient] ${response.statusCode} received – triggering auto-logout');
      AuthService.handleUnauthorized();
    } else if (body is Map &&
        body['message']?.toString() == 'Unauthenticated.') {
      debugPrint(
          '[ApiClient] Unauthenticated message received – triggering auto-logout');
      AuthService.handleUnauthorized();
    }

    Response response0 = Response(
      body: body ?? response.body,
      bodyString: response.body.toString(),
      headers: response.headers,
      statusCode: response.statusCode,
      statusText: response.reasonPhrase,
    );
    if (response0.statusCode != 200 &&
        response0.body != null &&
        response0.body is! String) {
      if (response0.body.toString().startsWith('{errors: [{code:')) {
        ErrorResponse errorResponse = ErrorResponse.fromJson(response0.body);
        response0 = Response(
            statusCode: response0.statusCode,
            body: response0.body,
            statusText: errorResponse.errors![0].message);
      } else if (response0.body.toString().startsWith('{message')) {
        response0 = Response(
            statusCode: response0.statusCode,
            body: response0.body,
            statusText: response0.body['message']);
      }
    } else if (response0.statusCode != 200 && response0.body == null) {
      response0 = const Response(statusCode: 0, statusText: noInternetMessage);
    }
    return response0;
  }
}

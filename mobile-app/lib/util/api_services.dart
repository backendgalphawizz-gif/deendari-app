import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:deenverse/util/shard_prefrences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart';

import 'app_data.dart';

class ApiException implements Exception {
  ApiException(this.errorMessage);

  String errorMessage;

  @override
  String toString() {
    return errorMessage;
  }
}

ApiBaseHelper apiBaseHelper = ApiBaseHelper();

class ApiBaseHelper {
  Future<dynamic> postAPICall(Uri url, Map param,
      {Map<String, String>? headers}) async {
    var responseJson;
    log('$url');
    log('$param');

    String token = await SharedPre.getStringValue(SharedPre.userToken);

    try {
      final Map<String, String> finalHeaders = {
        'Content-Type': 'application/x-www-form-urlencoded',
        ...?headers,
      };
      if (token.isNotEmpty) {
        finalHeaders['Authorization'] = 'Bearer $token';
      }

      final response = await post(
        url,
        body: param.isNotEmpty ? param : [],
        headers: finalHeaders,
      ).timeout(Duration(seconds: timeOut));

      log(response.body);
      responseJson = _response(response);
    } on SocketException catch (e) {
      Fluttertoast.showToast(msg: 'No Internet connection');
    } on TimeoutException {
      Fluttertoast.showToast(msg: 'Something Went wrong');
    } on Exception catch (e) {
      Fluttertoast.showToast(msg: 'Something Went wrong with ${e.toString()}');
      return responseJson;
    }

    return responseJson;
  }

  Future<dynamic> getAPICall(Uri url, {Map<String, String>? headers}) async {
    var responseJson;
    log('$url');

    var token = await SharedPre.getStringValue(SharedPre.userToken);

    final defaultHeaders = {
      'Content-Type': 'application/x-www-form-urlencoded',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    // Merge custom headers if provided
    final mergedHeaders = {
      ...defaultHeaders,
      ...?headers, // only adds if `headers` is not null
    };

    try {
      final response = await get(url, headers: mergedHeaders)
          .timeout(const Duration(seconds: timeOut));

      log('${response.statusCode}');
      responseJson = _response(response);
    } on SocketException {
      throw ApiException('No Internet connection');
    } on TimeoutException {
      throw ApiException('Something went wrong, Server not Responding');
    } on Exception catch (e) {
      throw ApiException('Something went wrong with ${e.toString()}');
    }

    return responseJson;
  }

  Future<dynamic> multipartRequest(
    Uri url,
    Map<String, String> fields, {
    File? imageFile,
    String imageFieldName = 'image',
  }) async {
    var token = await SharedPre.getStringValue(SharedPre.userToken);

    try {
      var request = MultipartRequest('POST', url);

      if (token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.headers['Accept'] = 'application/json';

      // Add fields
      request.fields.addAll(fields);

      // Add file if provided
      if (imageFile != null) {
        request.files
            .add(await MultipartFile.fromPath(imageFieldName, imageFile.path));
      }

      // Send request
      var streamedResponse =
          await request.send().timeout(Duration(seconds: timeOut));
      var response = await Response.fromStream(streamedResponse);

      log('multipart status: ${response.statusCode}');
      log('multipart body: ${response.body}');

      return _response(response);
    } on SocketException {
      Fluttertoast.showToast(msg: 'No Internet connection');
    } on TimeoutException {
      Fluttertoast.showToast(
          msg: 'Something went wrong, Server not Responding');
    } on Exception catch (e) {
      Fluttertoast.showToast(msg: 'Something Went wrong with ${e.toString()}');
    }

    return null;
  }

  dynamic _response(Response response) {
    switch (response.statusCode) {
      case 200:
        var responseJson = json.decode(response.body.toString());
        return responseJson;
      case 400:
        throw BadRequestException(response.body.toString());
      case 401:
        var responseJson = json.decode(response.body.toString());
        return responseJson;
      case 403:
        var responseJson = json.decode(response.body.toString());
        return responseJson;
      case 500:
      default:
        throw FetchDataException(
            'Error occurred while Communication with Server with StatusCode: ${response.statusCode}');
    }
  }
}

class CustomException implements Exception {
  final message;
  final prefix;

  CustomException([this.message, this.prefix]);

  @override
  String toString() {
    return "$prefix$message";
  }
}

class FetchDataException extends CustomException {
  FetchDataException([message])
      : super(message, 'Error During Communication: ');
}

class BadRequestException extends CustomException {
  BadRequestException([message]) : super(message, 'Invalid Request: ');
}

class UnauthorisedException extends CustomException {
  UnauthorisedException([message]) : super(message, 'Unauthorised: ');
}

class InvalidInputException extends CustomException {
  InvalidInputException([message]) : super(message, 'Invalid Input: ');
}

Map<String, String> get headers => {
      'Cookie': 'ci_session=3a2ad9ed3b163b1b2873213952605317b83816b3',
    };

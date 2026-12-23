import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../theme/app_color.dart';
import '../theme/dark_theme.dart';

class ToastMessage {
  static void show(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppColor.secondary,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}

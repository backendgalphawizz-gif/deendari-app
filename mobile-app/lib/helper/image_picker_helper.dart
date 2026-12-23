import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../widgets/ToastMessages.dart';

class ImagePickerHelper {
  static final ImagePicker _picker = ImagePicker();

  static Future<bool> ensurePermission(ImageSource source) async {
    if (kIsWeb) return true;
    if (!Platform.isAndroid && !Platform.isIOS) return true;

    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (status.isGranted) return true;
      ToastMessage.show('Please allow camera access to upload files.'.tr);
      return false;
    }

    // Android gallery selection uses the system photo picker and does not
    // need READ_MEDIA_IMAGES or storage permission.
    if (Platform.isAndroid) return true;

    final status = await Permission.photos.request();
    if (status.isGranted || status.isLimited) return true;
    ToastMessage.show('Please allow photo library access to choose files.'.tr);
    return false;
  }

  static Future<XFile?> pickImage({
    required ImageSource source,
    int imageQuality = 70,
    double? maxWidth,
    double? maxHeight,
  }) async {
    try {
      if (!await ensurePermission(source)) return null;

      return await _picker.pickImage(
        source: source,
        imageQuality: imageQuality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );
    } catch (e, stack) {
      debugPrint('ImagePickerHelper.pickImage error: $e');
      debugPrint('$stack');
      ToastMessage.show('Unable to open file picker. Please try again.'.tr);
      return null;
    }
  }
}

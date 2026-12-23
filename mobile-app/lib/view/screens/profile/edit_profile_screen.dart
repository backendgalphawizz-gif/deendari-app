import 'dart:io';

import 'package:deenverse/util/images.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../helper/image_picker_helper.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../../controller/edit_profile_controller.dart';
import '../../../util/app_constants.dart';
import '../../../widgets/ToastMessages.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final EditProfileController editProfileController =
      Get.put(EditProfileController());
  List<XFile>? _singleImages = [];

  // Track if any field has been modified
  late String _originalFullName;
  late String _originalGender;
  late String _originalImageUrl;
  bool _isFormModified = false;

  @override
  void initState() {
    super.initState();
    editProfileController.getProfile();

    // Add listeners to detect changes
    editProfileController.fullnameController.addListener(_checkFormModified);
    editProfileController.selectedGender.listen((_) => _checkFormModified());

    // Store original values after a brief delay to ensure profile is loaded
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _originalFullName = editProfileController.fullnameController.text;
          _originalGender = editProfileController.selectedGender.value;
          _originalImageUrl = editProfileController.profileImageUrl.value;
        });
      }
    });
  }

  @override
  void dispose() {
    editProfileController.fullnameController.removeListener(_checkFormModified);
    super.dispose();
  }

  void _checkFormModified() {
    bool modified = false;

    // Check if full name changed
    if (editProfileController.fullnameController.text != _originalFullName) {
      modified = true;
    }

    // Check if gender changed
    if (editProfileController.selectedGender.value != _originalGender) {
      modified = true;
    }

    // Check if image was changed
    if (_singleImages != null && _singleImages!.isNotEmpty) {
      modified = true;
    }

    if (mounted) {
      setState(() {
        _isFormModified = modified;
      });
    }
  }

  Future<File?> _compressTo2MB(File file) async {
    final dir = await getTemporaryDirectory();
    String targetPath =
        path.join(dir.path, "compressed_${path.basename(file.path)}");
    int quality = 80;
    File? compressedFile;
    while (quality > 20) {
      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: quality,
      );
      if (result == null) return null;
      compressedFile = File(result.path);
      final sizeInKB = compressedFile.lengthSync() / 1024;
      print("Compressed size: ${sizeInKB.toStringAsFixed(2)} KB");
      if (sizeInKB <= 2048) {
        return compressedFile;
      }
      quality -= 10;
    }
    return compressedFile;
  }

  Future<void> _pickImages({
    required bool isSingle,
    required bool fromCamera,
  }) async {
    try {
      final image = await ImagePickerHelper.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      );

      if (image == null) return;

      File originalFile = File(image.path);

      if (!originalFile.existsSync()) {
        ToastMessage.show("Image not found".tr);
        return;
      }
      File? compressedFile = await _compressTo2MB(originalFile);
      if (compressedFile == null) {
        ToastMessage.show("Image compress failed".tr);
        return;
      }

      final sizeInKB = compressedFile.lengthSync() / 1024;
      if (sizeInKB > 2048) {
        ToastMessage.show("Image must be under 2MB".tr);
        return;
      }
      XFile finalImage = XFile(compressedFile.path);

      setState(() {
        if (isSingle) {
          _singleImages = [finalImage];
        }
      });
      _checkFormModified();
      print("Final image path: ${compressedFile.path}");
      print("Final image size: ${sizeInKB.toStringAsFixed(2)} KB");
    } catch (e, s) {
      print("Image pick error: $e");
      print("Stacktrace: $s");
    }
  }

  void _showImageSourceDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text('Take from Camera'.tr),
                onTap: () {
                  Navigator.pop(context);
                  _pickImages(isSingle: true, fromCamera: true);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text('Choose from Gallery'.tr),
                onTap: () {
                  Navigator.pop(context);
                  _pickImages(isSingle: true, fromCamera: false);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildForm(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        SizedBox(
          height: 270,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 220,
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/icon/appbarbackground.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: SafeArea(
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 15),
                            child: Text(
                              'Update Profile'.tr,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 10,
                          top: 10,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_ios,
                                color: Colors.black),
                            onPressed: () => Get.back(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Theme.of(context).cardColor, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Obx(() {
                        final imageUrl = AppConstants.profileImageUrl(
                            editProfileController.profileImageUrl.value);
                        final ImageProvider avatarImage =
                            _singleImages != null && _singleImages!.isNotEmpty
                                ? FileImage(File(_singleImages!.first.path))
                                : imageUrl.isNotEmpty
                                    ? NetworkImage(imageUrl)
                                    : const AssetImage(
                                        Images.DEFAULTPROILFEIMAGE);
                        return CircleAvatar(
                          radius: 55,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: avatarImage,
                        );
                      }),
                    ),
                    GestureDetector(
                      onTap: () => _showImageSourceDialog(context),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF0D4634), // Green edit button
                        ),
                        child: const Icon(Icons.edit,
                            size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Obx(() {
        if (editProfileController.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF0D4634)));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(
                label: "Full Name".tr,
                controller: editProfileController.fullnameController,
                hint: "Enter Full Name".tr,
                onTap: () {
                  if (mounted && !_isFormModified) {
                    setState(() {
                      _isFormModified = true;
                    });
                  }
                }),
            const SizedBox(height: 16),
            _buildTextField(
                label: "Mobile No.".tr,
                controller: editProfileController.mobileNumberController,
                hint: "+91 1234567890",
                readOnly: true),
            const SizedBox(height: 16),
            _buildLabel("Gender".tr),
            const SizedBox(height: 8),
            _buildGenderDropdown(),
            // const SizedBox(height: 16),
            // _buildTextField(
            //   label: "Location".tr,
            //   controller: editProfileController.cityController,
            //   hint: "Enter Address".tr,
            // ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isFormModified
                    ? () {
                        File? imageFile =
                            _singleImages != null && _singleImages!.isNotEmpty
                                ? File(_singleImages!.first.path)
                                : null;
                        editProfileController.updateProfile(
                            imageFile: imageFile);
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isFormModified
                      ? const Color(0xFF0D4634)
                      : Colors.grey[400],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Update Profile'.tr,
                  style: TextStyle(
                    color: _isFormModified ? Colors.white : Colors.grey[600],
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).textTheme.bodyLarge?.color,
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          style: TextStyle(
              color: readOnly
                  ? Colors.grey
                  : Theme.of(context).textTheme.bodyLarge?.color),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Theme.of(context).hintColor),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color:
                      Theme.of(context).disabledColor.withValues(alpha: 0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color:
                      Theme.of(context).disabledColor.withValues(alpha: 0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color: readOnly
                      ? Theme.of(context).disabledColor.withValues(alpha: 0.2)
                      : const Color(0xFF0D4634)),
            ),
            fillColor: readOnly
                ? (isDark ? Colors.grey[800] : Colors.grey[200])
                : Theme.of(context).cardColor,
            filled: true,
          ),
        ),
      ],
    );
  }

  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
      value: editProfileController.selectedGender.value.isEmpty
          ? null
          : editProfileController.selectedGender.value,
      dropdownColor: Theme.of(context).cardColor,
      style: TextStyle(
          color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 16),
      decoration: InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF0D4634)),
        ),
        fillColor: Theme.of(context).cardColor,
        filled: true,
      ),
      items: ['Male', 'Female', 'Other'].map((String gender) {
        return DropdownMenuItem<String>(
          value: gender,
          child: Text(gender.tr),
        );
      }).toList(),
      onChanged: (String? newValue) {
        if (newValue != null) {
          editProfileController.selectedGender.value = newValue;
          _checkFormModified();
        }
      },
    );
  }
}

import 'dart:io';
import 'package:deenverse/view/base/custom_app_bar.dart';
import 'package:deenverse/view/base/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../helper/image_picker_helper.dart';
import '../../../controller/addto_member_controller.dart';
import '../../primartbutton/primary_button.dart';

class AddFamilyMember extends StatefulWidget {
  final dynamic appBackButton;
  const AddFamilyMember({super.key, required this.appBackButton});

  @override
  _AddFamilyMemberState createState() => _AddFamilyMemberState();
}

class _AddFamilyMemberState extends State<AddFamilyMember> {
  final _formKey = GlobalKey<FormState>();
  final controller = Get.put(AddFamilyMemberController());

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final cityController = TextEditingController();
  final relationController = TextEditingController();

  dynamic selectedGender = 'Male';
  File? profileImage;

  Future<void> _pickImage() async {
    final picked =
        await ImagePickerHelper.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        profileImage = File(picked.path);
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      // Map local UI inputs into the family-controller fields
      controller.fullNameCtrl.text = firstNameController.text.trim();
      controller.firstNameCtrl.text = firstNameController.text.trim();
      controller.lastNameCtrl.text = lastNameController.text.trim();
      controller.phoneCtrl.text = phoneController.text.trim();
      controller.cityCtrl.text = cityController.text.trim();
      controller.selectedGender.value =
          (selectedGender ?? '').toLowerCase().isNotEmpty
              ? (selectedGender ?? '')
              : '';
      controller.selectedRelation.value = relationController.text.trim();
      // Attach image files if present
      if (profileImage != null) {
        controller.photoFile.value = XFile(profileImage!.path);
      }

      // Submit via family API and await result
      final ok = await controller.submitFamilyMember();
      if (ok) {
        // Close this screen and notify caller to refresh
        Get.back(result: true);
        return;
      } else {
        // Show simple feedback
        showCustomSnackBar('Could not add member');
      }
    }
    firstNameController.clear();
    lastNameController.clear();
    phoneController.clear();
    emailController.clear();
    cityController.clear();
    relationController.clear();
    setState(() {
      selectedGender = null;
      profileImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Add Family Member", isBackButtonExist: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            _buildImagePicker(),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _buildField("First Name", firstNameController)),
                const SizedBox(width: 12),
                Expanded(child: _buildField("Last Name", lastNameController)),
              ],
            ),
            _buildField(
              "Phone Number",
              phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Enter phone number";
                }
                if (value.length != 10) {
                  return "Phone must be 10 digits";
                }
                return null;
              },
            ),
            _buildField(
              "Email",
              emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Enter email";
                }
                final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegex.hasMatch(value)) {
                  return "Enter a valid email";
                }
                return null;
              },
            ),
            _buildDropdownGender(),
            _buildField("City", cityController),
            _buildField("Relation", relationController),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: Obx(() => PrimaryBtn(
                    title: "Submit".tr,
                    isLoading: controller.isSubmitting.value,
                    onPressed:
                        controller.isSubmitting.value ? () {} : _submitForm,
                  )),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Upload Profile Picture",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        const SizedBox(height: 10),
        InkWell(
          onTap: _pickImage,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade100,
            ),
            child: profileImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(profileImage!, fit: BoxFit.cover),
                  )
                : const Center(
                    child:
                        Icon(Icons.camera_alt, size: 40, color: Colors.grey)),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownGender() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: selectedGender,
          items: ['Male', 'Female'].map((gender) {
            return DropdownMenuItem(value: gender, child: Text(gender));
          }).toList(),
          onChanged: (val) => setState(() => selectedGender = val!),
          decoration: const InputDecoration(
            labelText: 'Gender',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          ),
          validator: validator ??
              (value) {
                if (value == null || value.isEmpty) {
                  return "$label is required";
                }
                return null;
              },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

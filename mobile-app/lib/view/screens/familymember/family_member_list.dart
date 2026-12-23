import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controller/addto_member_controller.dart';
import '../../../theme/app_color.dart';
import '../nearby_mosque/add_member_screen.dart';
import '../../base/custom_app_bar.dart';
import 'add_family_member.dart';
import '../../base/custom_snackbar.dart';

class SubUserListScreen extends StatefulWidget {
  final dynamic appBackButton;
  const SubUserListScreen({super.key, required this.appBackButton});

  @override
  State<SubUserListScreen> createState() => _SubUserListScreenState();
}

class _SubUserListScreenState extends State<SubUserListScreen> {
  late AddFamilyMemberController controller;
  int _trustId = 0;

  @override
  void initState() {
    super.initState();

    // Read trustId from navigation arguments FIRST
    final args = Get.arguments;
    if (args != null && args is Map && args['trustId'] != null) {
      _trustId = args['trustId'] is int
          ? args['trustId'] as int
          : int.tryParse(args['trustId'].toString()) ?? 0;
    }

    // Use a tag so each trust gets its own isolated controller instance
    controller = Get.put(
      AddFamilyMemberController(),
      tag: 'family_$_trustId',
      permanent: false,
    );

    // Always set trustId on the controller BEFORE calling fetch
    controller.trustId = _trustId;

    controller.fetchFamilyList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Family Members", isBackButtonExist: true),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColor.primary,
        onPressed: () async {
          // Always ensure trustId is set before opening add screen
          controller.trustId = _trustId;
          controller.resetForAddMode();
          await Get.to(() => AddFamilyMemberScreen(
                trustId: _trustId,
                existingMember: null,
              ));
          controller.trustId = _trustId; // re-set after return (safe guard)
          controller.fetchFamilyList();
        },
        icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
        label:
            Text("Add Member".tr, style: const TextStyle(color: Colors.white)),
      ),
      body: Obx(() {
        if (controller.isLoadingFamilyList.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.green));
        }

        if (controller.familyList.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("No family members found",
                    style: TextStyle(fontSize: 16, color: Colors.grey)),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    // Manual retry + feedback
                    await controller.fetchFamilyList();
                    final cnt = controller.familyList.length;
                    showCustomSnackBarWithTitle(
                        'Fetch Result', 'Found $cnt member(s)');
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                )
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.familyList.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final user = controller.familyList[index];

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColor.primary.withValues(alpha: 0.1),
                    child: Text(
                      (user.firstName?.isNotEmpty == true)
                          ? user.firstName![0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName ??
                              '${user.firstName ?? ''} ${user.lastName ?? ''}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _infoRow(Icons.email_outlined, user.phone ?? ''),
                        _infoRow(Icons.phone_outlined, user.phone ?? ''),
                        _infoRow(Icons.location_on_outlined, user.city ?? ''),
                        _infoRow(
                            Icons.group_outlined, user.relationWithUser ?? ''),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                                onPressed: () async {
                                  controller.trustId = _trustId;
                                  await Get.to(() => AddFamilyMemberScreen(
                                      trustId: _trustId, existingMember: user));
                                  controller.trustId = _trustId;
                                  controller.fetchFamilyList();
                                },
                                icon:
                                    const Icon(Icons.edit, color: Colors.blue)),
                            IconButton(
                                onPressed: () async {
                                  final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                            title: Text('Confirm'.tr),
                                            content: Text(
                                                'Are you sure to delete?'.tr),
                                            actions: [
                                              TextButton(
                                                  onPressed: () =>
                                                      Get.back(result: false),
                                                  child: Text('No'.tr)),
                                              TextButton(
                                                  onPressed: () =>
                                                      Get.back(result: true),
                                                  child: Text('Yes'.tr)),
                                            ],
                                          ));
                                  if (ok == true) {
                                    // Ensure trustId is set before delete
                                    controller.trustId = _trustId;
                                    final res = await controller
                                        .deleteFamilyMember(user.id);
                                    if (res) controller.fetchFamilyList();
                                  }
                                },
                                icon: const Icon(Icons.delete,
                                    color: Colors.red)),
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        );
      }),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColor.primary.withValues(alpha: 0.7)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                color: Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

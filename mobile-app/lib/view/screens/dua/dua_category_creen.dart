import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controller/dua_controller.dart';
import '../../../helper/route_helper.dart';
import '../../base/custom_app_bar.dart';
class DuasScreen extends StatelessWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DuaController>(
      initState: (_) {
        Get.find<DuaController>().fetchDuaCategoryListData();
      },
      builder: (controller) {
        return Scaffold(
          backgroundColor: Get.isDarkMode ? Colors.grey[850]! : Colors.white,
          appBar: CustomAppBar(
            title: "all_duas".tr,
            isBackButtonExist: true,
            actions: [
              IconButton(
                tooltip: "add_dua".tr,
                onPressed: () {
                  Get.toNamed(RouteHelper.laguage1);
                },
                icon: Image.asset(
                  'assets/icon/language.png',
                  color: Get.isDarkMode ? Colors.grey[850]! : Colors.grey[200]!,
                ),
              ),
            ],
          ),
          body: controller!.isDuaListLoading.value
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.green))
              : (controller.duaApiDatas != null &&
                      controller.duaApiDatas!.data != null &&
                      controller.duaApiDatas!.data!.isEmpty)
                  ? const Center(
                      child: Text(
                        'No data available',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          children: [
                            const SizedBox(height: 20),

                            // Search bar
                            Container(
                              height: 35,
                              width: MediaQuery.of(context).size.width * 0.60,
                              decoration: BoxDecoration(
                                color: Get.isDarkMode
                                    ? Colors.grey[850]!
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 1.2,
                                ),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: const [
                                  Icon(Icons.search, color: Colors.grey),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      decoration: InputDecoration(
                                        hintText: 'Search..',
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount:
                                  controller.duaApiDatas?.data?.length ?? 0,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 1.1,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemBuilder: (context, index) {
                                final category =
                                    controller?.duaApiDatas?.data![index];
                                return GestureDetector(
                                  onTap: () {
                                    print("object");
                                    Get.toNamed(
                                      RouteHelper.dua,
                                      arguments: {
                                        'id': category?.id,
                                        'title': category?.enShortName,
                                      },
                                    );

                                    print("111111111111111111");
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      image: const DecorationImage(
                                        image: AssetImage(
                                            'assets/icon/dua_category_card.png'),
                                        fit: BoxFit.cover,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          CircleAvatar(
                                            radius: 26,
                                            backgroundColor: Colors.transparent,
                                            child: ClipOval(
                                              child: Image.asset(
                                                'assets/icon/moon.png',
                                                width: 36,
                                                height: 36,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              SizedBox(
                                                width: 70,
                                                child: Text(
                                                  category?.enShortName ?? '',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 8.0),
                                                child: SizedBox(
                                                  width: 70,
                                                  child: Text(
                                                    category?.arShortName ?? '',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "${controller.duaApiDatas?.data?.length ?? 0} Duas",
                                                style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
        );
      },
    );
  }
}

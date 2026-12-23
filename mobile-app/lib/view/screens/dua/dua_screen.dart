import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:deenverse/controller/dua_controller.dart';
import 'package:deenverse/data/repository/dua_list_repo.dart';
import 'package:deenverse/helper/route_helper.dart';
import 'package:deenverse/view/base/custom_app_bar.dart';
// import 'package:deenverse/view/base/tabbar_button.dart';
import 'package:deenverse/view/screens/dua/api%20dua/api_dua_list_widget.dart';
// import 'package:deenverse/view/screens/dua/local%20stroge%20dua/user_added_dua_list_widget.dart';
import '../../../util/dimensions.dart';

class DuaScreen extends StatefulWidget {
  final dynamic id;
  final dynamic title;
  final bool appBackButton;
  const DuaScreen({super.key, required this.appBackButton ,  required this.id ,  required this.title});

  @override
  State<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends State<DuaScreen> {
  @override
  void initState() {
    Get.put(DuaRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Get.find<DuaController>().fetchDuaListData(widget.id);
    return Scaffold(
      // Appbar start ===>
      appBar: CustomAppBar1(
        title: "all_duas".tr,
        isBackButtonExist: widget.appBackButton == true ? true : false,

      ),

      // body start ===>
      body: GetBuilder<DuaController>(
        builder: (duaListController) {
          return const ApiDuaListWidgets();
          /*
          return DefaultTabController(
            length: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // tabbar start
                // TabBar(
                //   dividerColor: Theme.of(context).scaffoldBackgroundColor,
                //   padding: const EdgeInsets.symmetric(
                //     horizontal: Dimensions.PADDING_SIZE_DEFAULT,
                //     vertical: Dimensions.PADDING_SIZE_EXTRA_SMALL,
                //   ),
                //   labelPadding: const EdgeInsets.symmetric(
                //       horizontal: Dimensions.PADDING_SIZE_EXTRA_SMALL),
                //   isScrollable: false,
                //   indicator: BoxDecoration(
                //     color: Theme.of(context).primaryColor,
                //     borderRadius:
                //         BorderRadius.circular(Dimensions.RADIUS_SMALL),
                //   ),
                //   tabs: [
                //     tabBarButton('dua'.tr, context),
                //     tabBarButton('added_dua'.tr, context),
                //   ],
                // ),
                // tabbar view
                SizedBox(height: 10,),
                Expanded(
                  child: TabBarView(
                    children: [
                      // api dua list
                      const ApiDuaListWidgets(),

                      // local stroge dua list
                      UserAddedDuaWidget(),
                    ],
                  ),
                ),
              ],
            ),
          );
          */
        },
      ),
    );
  }
}

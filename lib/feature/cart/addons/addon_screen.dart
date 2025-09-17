import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/cart/addons/widgets/mobile/add_task_details_mobile.dart';
import 'package:bookmytask/feature/cart/addons/widgets/web/add_task_details_web.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AddonScreenModelSheet extends StatelessWidget {
  const AddonScreenModelSheet(
      {this.service,
        this.isYourTaskList = false,
        this.currentAddons,
        this.currentAddonSelections,
        required this.categoryId,
        this.packageId,
        this.packageBookingId,
        this.isPackageServiceBooking = false,
        this.optionId,
        super.key});
  final bool isYourTaskList;
  final ServiceModel? service;
  final List<AddOnModel>? currentAddons;
  final Map<int, dynamic>? currentAddonSelections;
  final int categoryId;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;
  final int? optionId;

  @override
  Widget build(BuildContext context) {

    if(kIsWeb) {
       return ConstrainedBox(
         constraints: BoxConstraints(
           maxHeight: MediaQuery.of(context).size.height * 0.4,
         ),
         child: IntrinsicHeight(
           child: AddTaskDetailsWeb(
             isYourTaskList: isYourTaskList,
             service: service,
             scrollController: ScrollController(),
             currentAddons: currentAddons,
             currentAddonSelections: currentAddonSelections,
             categoryId: categoryId,
             packageId: packageId,
             packageBookingId: packageBookingId,
             isPackageServiceBooking: isPackageServiceBooking,
             optionId: optionId,
           ),
         ),
       );
     }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const [0.5, 0.7, 0.95],
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -28,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 48,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: AddTaskDetailsMobile(
                    isYourTaskList: isYourTaskList,
                    service: service,
                    scrollController: scrollController,
                    currentAddons: currentAddons,
                    currentAddonSelections: currentAddonSelections,
                    categoryId: categoryId,
                    packageId: packageId,
                    packageBookingId: packageBookingId,
                    isPackageServiceBooking: isPackageServiceBooking,
                    optionId: optionId,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
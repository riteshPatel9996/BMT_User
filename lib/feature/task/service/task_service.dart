import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/providers/fetch_addons_provider.dart';
import 'package:bookmytask/feature/task/providers/questionnaire_provider.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/screens/your_task_list.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final taskServiceProvider = Provider.autoDispose<TaskService>((ref) {
  return TaskService(ref: ref);
});

class TaskService {
  final Ref ref;
  TaskService({required this.ref});
  Future<void> addTask(ServiceModel service, int categoryId,
      BuildContext context, WidgetRef widgetRef) async {
    // Use service-specific loading state
    if (service.id == null) {
      // Handle case where service ID is null
      return;
    }
    ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, true);

    if (service.pricingType == "QUESTION_BASED" ||
        (service.type == "PACKAGE" &&
            service.packageSubtype == "LINKED_TO_SERVICE")) {
      ref.read(bookingProvider.notifier).reset();
      try {
        int serviceIdToUse = service.id!;
        String serviceNameToUse = service.name ?? '-';
        // If it's a package, fetch the actual service ID from the package
        if (service.type == "PACKAGE" &&
            service.packageSubtype == "LINKED_TO_SERVICE") {
          serviceIdToUse = await ref
              .read(fetchServiceIdForPackageProvider(service.id!).future);
        }
        ref
            .read(serviceLoadingProvider.notifier)
            .setLoading(service.id!, false);

// open diff. sheet for web and mobile

        if (kIsWeb) {
          showDialog(
            context: context,
            builder: (context) => CommonWebModalSheet(
              child: IntrinsicWidth(
                child: IntrinsicHeight(
                  child: DynamicQuestionnaireWidget(
                    service: service,
                    categoryId: categoryId,
                    serviceName: serviceNameToUse,
                    serviceId: serviceIdToUse,
                  ),
                ),
              ),
            ),
          );
        } else {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => CommonBottomSheet(
              child: DynamicQuestionnaireWidget(
                service: service,
                categoryId: categoryId,
                serviceName: serviceNameToUse,
                serviceId: serviceIdToUse,
              ),
            ),
          );
        }
      } catch (e) {
        ref
            .read(serviceLoadingProvider.notifier)
            .setLoading(service.id!, false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading package details: $e')),
        );
      }
    } else {
      final shouldSkip = await shouldSkipAddOnsStep(service);
      if (shouldSkip) {
        final isPackage = service.type == "PACKAGE";
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => YourTaskList(
              service: service,
              selectedAddons: [],
              canEditAddons: false,
              packageId: isPackage ? service.id : null,
              isFromPackage: isPackage,
              categoryId: categoryId,
            ),
          ),
        );
      } else {
        if (kIsWeb) {
          showDialog(
            context: context,
            builder: (context) => CommonWebModalSheet(
              child: IntrinsicWidth(
                child: IntrinsicHeight(
                  child: AddTaskModelSheet(
                    service: service,
                    isYourTaskList: false,
                    categoryId: categoryId,
                  ),
                ),
              ),
            ),
          );
          // showDialog(
          //   context: context,
          //   barrierColor: Colors.black54,
          //   builder: (context) {
          //     return Dialog(
          //       backgroundColor: Colors.transparent,
          //       insetPadding:
          //           const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          //       child: Container(
          //         // REMOVE constraints and use Intrinsic* widgets if needed
          //         decoration: BoxDecoration(
          //           color: Colors.white,
          //           borderRadius: BorderRadius.circular(20),
          //           boxShadow: [
          //             BoxShadow(
          //               color: Colors.black.withOpacity(0.1),
          //               blurRadius: 10,
          //               spreadRadius: 2,
          //             ),
          //           ],
          //         ),
          //         child: IntrinsicWidth(
          //           // Optional: ensure width adapts to content
          //           child: IntrinsicHeight(
          //             // Optional: ensure height adapts to content
          //             child: AddTaskModelSheet(
          //               service: service,
          //               isYourTaskList: false,
          //               categoryId: categoryId,
          //             ),
          //           ),
          //         ),
          //       ),
          //     );
          //   },
          // );
        } else {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return AddTaskModelSheet(
                service: service,
                isYourTaskList: false,
                categoryId: categoryId,
              );
            },
          );
        }
      }
      ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, false);
    }
  }

  Future<bool> shouldSkipAddOnsStep(ServiceModel? service) async {
    try {
      final addOns = await ref.read(addOnsProvider(service?.id ?? 0).future);
      if (addOns.isEmpty) {
        return true;
      }
      return false;
    } catch (e) {
      return true;
    }
  }
}

import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/providers/questionnaire_provider.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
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
        if (kIsWeb) {
          showDialog(
            context: context,
            builder: (context) => CommonBottomSheet(
              child: DynamicQuestionnaireWidget(
                service: service,
                categoryId: categoryId,
                serviceName: serviceNameToUse,
                serviceId: serviceIdToUse,
              ),
            ),
          );
        } else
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
      } catch (e) {
        ref
            .read(serviceLoadingProvider.notifier)
            .setLoading(service.id!, false);
        // Handle error - show a snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading package details: $e')),
        );
      }
    } else {
      await AddTaskModelSheet.showConditionally(
        context: context,
        ref: widgetRef,
        service: service,
        categoryId: categoryId,
      );
      ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, false);
    }
  }
}

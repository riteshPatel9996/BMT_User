import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ServicesList extends ConsumerWidget {
  const ServicesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesProvider);

    return servicesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) {
        debugPrint("ERROR CAUGHT:::::::: $error \n $stackTrace");
        return Center(
          child: Text('Error:::::: ${error.toString()}'),
        );
      },
      data: (services) {
        if (services.isEmpty) {
          return const Center(child: Text('No services found'));
        }

        return ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: services.length,
          shrinkWrap: true,
          itemBuilder: (context, index) {
            final service = services[index];
            return CategoryServiceCard(
              onViewDetailsTap: () {
                ref.read(bookingProvider.notifier).reset();
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) =>  TaskDetailsScreen(service: service,),
                );
              },
              onAddTaskTap: () {
                if(service.pricingType == "QUESTION_BASED") {
                  ref.read(bookingProvider.notifier).reset();
                  showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) =>   CommonBottomSheet(
                    child: DynamicQuestionnaireWidget(serviceName: service.name ?? '-', serviceId: service.id ?? -999),
                    //Express Cleaning
                  ),
                );
                }
              },
              service: service
            );
          },
          separatorBuilder: (BuildContext context, int index) {
            return verticalSpaceRegular;
          },
        );
      },
    );
  }
}

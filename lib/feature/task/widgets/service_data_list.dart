
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_widget.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ServiceDataList extends ConsumerWidget {
  const ServiceDataList({
    super.key,
    required this.services,
    required this.categoryId,
  });
  final List<ServiceModel> services;
  final int categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: services.length,
          shrinkWrap: true,
          itemBuilder: (context, index) {
            final service = services[index];
            // Get service-specific loading state
            final isServiceLoading = service.id != null ? ref.watch(serviceLoadingProvider)[service.id!] ?? false: false;
            return CategoryServiceCard(
              isLoading: isServiceLoading,
              onViewDetailsTap: () {
                ref.read(bookingProvider.notifier).reset();
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => TaskDetailsScreen(
                    categoryId: categoryId,
                    service: service,
                  ),
                );
              },
              onAddTaskTap: () async {
                if (service.packageSubtype == 'ENQUIRY') {
                  await enquireNow(
                    context,
                    ref,
                    serviceId: service.id ?? 0,
                    serviceName: service.name ?? '',
                    serviceDescription: service.description ?? '',
                    flowId: service.flowId ?? 0,
                  );
                } else {
                  ref.read(taskServiceProvider).addTask(service, categoryId, context, ref);
                }
              },
              service: service,
            );
          },
          separatorBuilder: (BuildContext context, int index) {
            return verticalSpaceRegular;
          },
        ),
      ],
    );
  }
}






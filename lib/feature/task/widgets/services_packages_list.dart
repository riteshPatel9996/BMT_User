import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_widget.dart';
import 'package:bookmytask/feature/home/providers/discounted_services_provider.dart';
import 'package:bookmytask/feature/home/providers/search_provider.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/widgets/service_data_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';

class ServicesList extends ConsumerStatefulWidget {
  ServicesList({required this.tagId, required this.categoryId, super.key});
  int categoryId;
  int? tagId;

  @override
  ConsumerState<ServicesList> createState() => _ServicesListState();
}

class _ServicesListState extends ConsumerState<ServicesList> {
  @override
  Widget build(BuildContext context) {
    final selectedSearchResult = ref.watch(selectedSearchResultProvider);
    final servicesAsync = ref.watch(fetchServicesAndPackageProvider(
        (categoryId: widget.categoryId, tagId: widget.tagId)));
    return servicesAsync.when(
      data: (services) {
        if (services.isEmpty) {
          return const Center(child: Text('No services found'));
        }

        // Filter services based on selectedSearchResult
        List<ServiceModel> filteredServices = services;
        if (selectedSearchResult != null) {
          final searchType = selectedSearchResult['type'] as String?;
          final searchId = selectedSearchResult['id'] as int?;

          if (searchType != null && searchId != null) {
            filteredServices = services.where((service) {
              if (searchType == 'service') {
                return service.id == searchId;
              } else if (searchType == 'package') {
                return service.id == searchId;
              }
              return false;
            }).toList();
          }
        }

        if (filteredServices.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Text('No matching service found'),
            ),
          );
        }
        return ServiceDataList(services: filteredServices, categoryId: widget.categoryId);
      },
      loading: () => const Center(
          child: CircularProgressIndicator(
        color: AppColors.primary,
      )),
      error: (error, stackTrace) {
        return Center(
          child: Text('Error:::::: ${error.toString()}'),
        );
      },
    );
  }
}

import 'package:bookmytask/feature/home/providers/search_provider.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/widgets/service_data_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';

class ServicesList extends ConsumerStatefulWidget {
  const ServicesList({required this.tagId, required this.categoryId, this.serviceId, super.key});
  final int categoryId;
  final int? tagId;
  final int? serviceId;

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
        List<ServiceModel> filteredServices = services;
        if (widget.serviceId != null) {
          filteredServices = services.where((service) {
            return service.id == widget.serviceId;
          }).toList();
        }
        else if (selectedSearchResult != null) {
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

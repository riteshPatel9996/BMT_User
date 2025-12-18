import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/search_provider.dart';
import 'package:bookmytask/feature/service/web_widgets/service_card_with_title.dart';
import 'package:bookmytask/feature/service/web_widgets/services_list_web_shimmer.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/providers/tags_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServicesListWeb extends ConsumerStatefulWidget {
  const ServicesListWeb({super.key, required this.categoryId, this.serviceId});
  final int categoryId;
  final int? serviceId;

  @override
  ConsumerState<ServicesListWeb> createState() => _ServicesListWebState();
}

class _ServicesListWebState extends ConsumerState<ServicesListWeb> {
  String navTitle = "All";
  IconData? navIcon;

  @override
  Widget build(BuildContext context) {
    final selectedTagId = ref.watch(selectedTagProvider);
    final selectedSearchResult = ref.watch(selectedSearchResultProvider);
    final tagIdToPass = (selectedTagId == null || selectedTagId == allTagId)? null: selectedTagId;
    final servicesAsync = ref.watch(fetchServicesAndPackageProvider((categoryId: widget.categoryId, tagId: tagIdToPass)));
    final tagsAsync = ref.watch(tagsProvider);
    tagsAsync.whenData((tags) {
      final selectedTag = tags.firstWhere(
        (tag) => tag.id == selectedTagId,
        orElse: () => tags.first,
      );
      navTitle = selectedTag.name;
      navIcon = selectedTag.icon;
    });

    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                navIcon ?? Icons.local_offer,
                color: AppColors.primary,
                size: 16,
              ),
              horizontalSpaceTiny,
              Text(
                navTitle,
                style: (appTextTheme.displaySmall)?.copyWith(
                  fontSize: kIsWeb ? 12 : 12.sp,
                  color: AppColors.primary,
                ),
              ),
              horizontalSpaceSmall,
              const Expanded(
                  child: Padding(
                padding: EdgeInsets.only(top: 8.0, bottom: 8),
                child: Divider(
                  color: AppColors.primary,
                ),
              )),
            ],
          ),
          verticalSpaceMedium,
          // Make services list scrollable while keeping tags static
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height *
                  0.8, // 70% of screen height
            ),
            child: servicesAsync.when(
              data: (services) {
                if (services.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No services found for this category'),
                    ),
                  );
                }

                // Filter services based on serviceId or selectedSearchResult
                List<ServiceModel> filteredServices = services;
                bool isFiltered = false;
                
                // First check if serviceId is provided (from InfoChipsSection navigation)
                if (widget.serviceId != null) {
                  filteredServices = services.where((service) {
                    return service.id == widget.serviceId;
                  }).toList();
                  isFiltered = true;
                } else if (selectedSearchResult != null) {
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
                    isFiltered = true;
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
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: filteredServices.length,
                        itemBuilder: (context, index) {
                          final service = filteredServices[index];
                          return ServiceCardWithTitle(service: service, categoryId: widget.categoryId);
                        },
                        separatorBuilder: (context, index) =>verticalSpaceMedium,
                      ),
                    ),
                  ],
                );
              },
              error: (error, stackTrace) => Center(
                child: Text('Error: ${error.toString()}'),
              ),
              loading: () => const ServiceCardShimmer(),
            ),
          ),
        ],
      ),
    );
  }
}

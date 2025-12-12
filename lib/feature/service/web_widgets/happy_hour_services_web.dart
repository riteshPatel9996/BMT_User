import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/happy_hour_services_provider.dart';
import 'package:bookmytask/feature/service/web_widgets/service_card_with_title.dart';
import 'package:bookmytask/feature/service/web_widgets/services_list_web_shimmer.dart';
import 'package:bookmytask/feature/task/providers/selected_happy_hour_category_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HappyHourServicesListWeb extends ConsumerStatefulWidget {
  const HappyHourServicesListWeb({super.key, required this.categoryId});
  final int? categoryId;

  @override
  ConsumerState<HappyHourServicesListWeb> createState() =>
      _HappyHourServicesListWebState();
}

class _HappyHourServicesListWebState extends ConsumerState<HappyHourServicesListWeb> {
  @override
  Widget build(BuildContext context) {
    final selectedHappyHourCategoryId =
        ref.watch(selectedHappyHourCategoryProvider);
    final happyHourServices = ref.watch(happyHourServicesProvider(
        HappyHourServicesParams(
          categoryId: selectedHappyHourCategoryId,
          limit: 10,
        )));

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Happy Hour Services',
              style: appTextTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.secondary,
              ),
            ),
          ),
          verticalSpaceMedium,
          // Use ConstrainedBox instead of Expanded to avoid unbounded constraints
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: happyHourServices.when(
              data: (services) {
                if (services == null || services.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No happy hour services available'),
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: services.length,
                  itemBuilder: (context, index) {
                    final service = services[index];
                    return ServiceCardWithTitle(
                      service: service,
                      categoryId: widget.categoryId ?? 0,
                    );
                  },
                  separatorBuilder: (context, index) => verticalSpaceMedium,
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

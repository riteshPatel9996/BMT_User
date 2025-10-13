import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/feature/home/providers/happy_hour_services_provider.dart';
import 'package:bookmytask/feature/task/providers/selected_happy_hour_category_provider.dart';
import 'package:bookmytask/feature/task/widgets/service_data_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/text_theme.dart';

class HappyHourServicesList extends ConsumerStatefulWidget {
  const HappyHourServicesList({required this.categoryId, super.key});
  final int categoryId;

  @override
  ConsumerState<HappyHourServicesList> createState() =>
      _HappyHourServicesListState();
}

class _HappyHourServicesListState extends ConsumerState<HappyHourServicesList> {
  @override
  Widget build(BuildContext context) {
    final selectedHappyHourCategoryId =
        ref.watch(selectedHappyHourCategoryProvider);
    final happyHourServices =ref.watch(happyHourServicesProvider(HappyHourServicesParams(
      categoryId: selectedHappyHourCategoryId,
      limit: 5,
    )));
    return happyHourServices.when(
      data: (services) {
        if (services == null || services.isEmpty) {
          return  Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0,vertical: 16),
            child: Center(child:   Text('Currently, there are no happy hour services available.',
                textAlign: TextAlign.center,
                style: appTextTheme.bodyMedium
                    ?.copyWith(color: AppColors.secondary)),
            ),
          );
        }
        return ServiceDataList(
            services: services, categoryId: widget.categoryId);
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

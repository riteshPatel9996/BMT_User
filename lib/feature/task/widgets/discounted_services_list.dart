
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/feature/home/providers/discounted_services_provider.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:bookmytask/feature/task/widgets/service_data_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DiscountedServicesList extends ConsumerStatefulWidget {
  const DiscountedServicesList({required this.categoryId, super.key});
  final int categoryId;

  @override
  ConsumerState<DiscountedServicesList> createState() => _DiscountedServicesListState();
}

class _DiscountedServicesListState   extends ConsumerState<DiscountedServicesList> {
  @override
  Widget build(BuildContext context) {
    final selectedDiscountedCategoryId = ref.watch(selectedDiscountedCategoryProvider);
    final discountService = ref.watch(discountedOfferingsServicesProvider(DiscountedOfferingsParams(categoryId: selectedDiscountedCategoryId, includeFreeDiscounts: true,)));
    return discountService.when(
      data: (services) {
        if (services == null || services.isEmpty) {
          return const Center(child: Text('No services found'));
        }
        return ServiceDataList(services: services, categoryId: widget.categoryId);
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

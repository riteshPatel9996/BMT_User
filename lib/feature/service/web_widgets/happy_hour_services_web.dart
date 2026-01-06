import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';
import 'package:bookmytask/feature/home/providers/happy_hour_services_provider.dart';
import 'package:bookmytask/feature/service/web_widgets/service_card_with_title.dart';
import 'package:bookmytask/feature/service/web_widgets/services_list_web_shimmer.dart';
import 'package:bookmytask/feature/task/providers/selected_happy_hour_category_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    final categoriesAsync = ref.watch(categoriesProvider);
    final happyHourServices = ref.watch(happyHourServicesProvider(
        HappyHourServicesParams(
          categoryId: selectedHappyHourCategoryId,
          limit: 10,
        )));

    // Compute icon and name from selected category
    final iconAndName = categoriesAsync.when(
      data: (categories) {
        if (selectedHappyHourCategoryId == null) {
          return {'name': 'All', 'icon': Icons.clear_all};
        } else {
          final selectedCategory = categories.firstWhere(
            (cat) => cat.id == selectedHappyHourCategoryId,
            orElse: () => categories.isNotEmpty ? categories.first : categories.first,
          );
          return {
            'name': selectedCategory.name,
            'icon': selectedCategory.iconSvg ?? selectedCategory.fallbackIcon ?? Icons.local_offer,
          };
        }
      },
      loading: () => {'name': 'All', 'icon': Icons.clear_all},
      error: (_, __) => {'name': 'All', 'icon': Icons.clear_all},
    );
    
    final navTitle = iconAndName['name'] as String;
    final navIcon = iconAndName['icon'];

    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              _buildIcon(navIcon),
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
                ),
              ),
            ],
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

  Widget _buildIcon(dynamic icon) {
    if (icon == null) {
      return Icon(
        Icons.clear_all,
        color: AppColors.primary,
        size: 16,
      );
    }

    // Check if icon is IconData or String (SVG)
    if (icon is IconData) {
      return Icon(
        icon,
        color: AppColors.primary,
        size: 16,
      );
    } else if (icon is String) {
      // SVG string
      return SvgPicture.string(
        icon,
        height: 16,
        width: 16,
        colorFilter: const ColorFilter.mode(
          AppColors.primary,
          BlendMode.srcIn,
        ),
      );
    } else {
      return Icon(
        Icons.clear_all,
        color: AppColors.primary,
        size: 16,
      );
    }
  }
}

import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/gradients.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/gradient_text_widget.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';
import 'package:bookmytask/feature/home/providers/selected_category_provider.dart';
import 'package:bookmytask/feature/home/widgets/service_item_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ScrollableServicesWidget extends ConsumerStatefulWidget {
  const ScrollableServicesWidget({super.key});

  @override
  ConsumerState<ScrollableServicesWidget> createState() => _ScrollableServicesWidgetState();
}

class _ScrollableServicesWidgetState extends ConsumerState<ScrollableServicesWidget> {
  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final ScrollController scrollController = ScrollController();
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);

    return SymmetricPadding.horizontal(
      child:
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GradientText(
                text: "Darwaja making\nDarrrrrrrrr Daravani Noise?",
                style: appTextTheme.titleLarge!.copyWith(
                  fontSize: kIsWeb ? 24 : 24.sp,
                ),
                gradientColors: const [
                  Color(0xFF61007D), // #61007D
                  Color(0xFFB000E3), // #B000E3
                ],
              ),
              Text('Book Our Carpenter', style: appTextTheme.titleLarge?.copyWith(
                fontSize: kIsWeb ? 24 : 24.sp,
                color: AppColors.orangeColor,
              ),),
              verticalSpaceMedium,
              categoriesAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stackTrace) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text('Error: ${error.toString()}'),
                    ),
                  );
                },
                data: (categories) {
                  if (categories.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text('No categories found'),
                      ),
                    );
                  }
          
                  return GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 1.0,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          ref.read(selectedCategoryProvider.notifier).state = categories[index].id;
                          context.router.push(TaskCategoriesRoute(
                              categoryId: categories[index].id));
                        },
                        behavior: HitTestBehavior.opaque,
                        child: ServiceItemCard(
                          category: categories[index],
                        ),
                      );
                    },
                  );
                },
              ),
                  ],
                ),
    );
  }
} 
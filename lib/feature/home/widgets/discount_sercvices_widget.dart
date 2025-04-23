import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/service/screens/service_web.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';
import 'package:bookmytask/feature/home/providers/selected_category_provider.dart';
import 'package:bookmytask/feature/home/widgets/service_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DiscountServicesWidget extends ConsumerWidget {
  const DiscountServicesWidget({super.key, required this.width});
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    final horizontalPadding = width * 0.1;
    final ScrollController scrollController = ScrollController();
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final isMobileDevice = ref.watch(checkDeviceProvider);

    return Padding(
      padding:
      EdgeInsets.symmetric(horizontal: isMobile ? 8.0 : horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalSpaceRegular,
          categoriesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) {
              return Center(
              child: Text('Error: ${error.toString()}'),
            );},
            data: (categories) {
              if (categories.isEmpty) {
                return const Center(child: Text('No categories found'));
              }

              if (isMobile) {
                return SizedBox(
                  height: isMobileDevice ? 250 : 320,
                  child: GridView.builder(
                    shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(4),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1,
                      crossAxisSpacing: 1,
                      mainAxisSpacing: 1,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          ref.read(selectedCategoryProvider.notifier).state = categories[index].id;
                          print("CATEGORY ID::::::: ${categories[index].id}");
                          context.router.push(const TaskCategoriesRoute());
                        },
                        child: ServiceItemCard(
                          category: categories[index],
                        ),
                      );
                    },
                  ),
                );
              } else {
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.white.withOpacity(0),
                            Colors.white,
                            Colors.white,
                            Colors.white.withOpacity(0.0),
                          ],
                          stops: const [0.0, 0.05, 0.95, 1.0],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.dstIn,
                      child: SizedBox(
                        height: 200,
                        child: ListView.separated(
                          controller: scrollController,
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            return InkWell(
                              onTap: (){
                                Navigator.push(context, MaterialPageRoute(builder: (context)=> ServiceWeb()));
                              },
                              child: ServiceItemCard(
                                category: categories[index],
                              ),
                            );
                          },
                          separatorBuilder: (BuildContext context, int index) {
                            return horizontalSpaceSmall;
                          },
                        ),
                      ),
                    ),
                    // Left Arrow
                    Positioned(
                      left: -16,
                      top: 50,
                      child: IconButton(
                        onPressed: () {
                          scrollController.animateTo(
                            scrollController.offset - 300,
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                          );
                        },
                        icon: const Icon(
                          Icons.chevron_left,
                          size: 24,
                          color: AppColors.orangeColor,
                        ),
                      ),
                    ),
                    // Right Arrow
                    Positioned(
                      top: 50,
                      right: -16,
                      child: IconButton(
                        onPressed: () {
                          scrollController.animateTo(
                            scrollController.offset + 300,
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                          );
                        },
                        icon: const Icon(
                          Icons.chevron_right,
                          size: 24,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
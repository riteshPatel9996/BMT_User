import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';
import 'package:bookmytask/feature/home/providers/selected_category_provider.dart';
import 'package:bookmytask/feature/home/service/search_service.dart';
import 'package:bookmytask/feature/home/widgets/service_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

class DiscountServicesWidget extends ConsumerStatefulWidget {
  const DiscountServicesWidget({
    super.key,
  });

  @override
  ConsumerState<DiscountServicesWidget> createState() =>
      _DiscountServicesWidgetState();
}

class _DiscountServicesWidgetState
    extends ConsumerState<DiscountServicesWidget> {
  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final ScrollController scrollController = ScrollController();
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);

    return Column(
      children: [
        isMobile ? const SizedBox.shrink() : verticalSpaceRegular,
        categoriesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            return Center(
              child: Text('Error: ${error.toString()}'),
            );
          },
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
                  padding: const EdgeInsets.all(6),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1,
                    crossAxisSpacing: 1,
                    mainAxisSpacing: 1,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        ref.read(selectedCategoryProvider.notifier).state =
                            categories[index].id;
                        // Use SearchService to clear search state
                        ref.read(searchServiceProvider).clearSearchState();
                        context.router.push(TaskCategoriesRoute(
                            categoryName: categories[index].name,
                            categoryId: categories[index].id,
                            categoryImage: categories[index].imageUrl,

                        ));
                      },
                      behavior: HitTestBehavior.opaque,
                      child: ServiceItemCard(
                        category: categories[index],
                      ),
                    );
                  },
                ),
              );
            } else {
              final cardHeight = isMobileDevice ? 112.0 : 144.0;
              final listHeight = cardHeight;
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
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SizedBox(
                          height: listHeight,
                          child: ListView.separated(
                            clipBehavior: Clip.none,
                            controller: scrollController,
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              return MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: HoverableServiceCard(
                                  onTap: () {
                                    ref.read(searchServiceProvider).clearSearchState();
                                    context.router.push(ServiceWebRoute(categoryName: categories[index].name,categoryId: categories[index].id,isComeFromDiscountedServices: false));
                                  },
                                  category: categories[index],
                                ),
                              );
                            },
                            separatorBuilder:
                                (BuildContext context, int index) {
                              return horizontalSpaceSmall;
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  // Left Arrow
                  Positioned(
                    left: -16,
                    top: cardHeight / 3,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: IconButton(
                        onPressed: () {
                          scrollController.animateTo(
                            scrollController.offset - 300,
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                          );
                        },
                        icon: const Icon(
                          size: 40,
                          Icons.chevron_left,
                          color: AppColors.orangeColor,
                        ),
                      ),
                    ),
                  ),
                  // Right Arrow
                  Positioned(
                    top: cardHeight / 3,
                    right: -16,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: IconButton(
                        onPressed: () {
                          scrollController.animateTo(
                            scrollController.offset + 300,
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                          );
                        },
                        icon: const Icon(
                          size: 40,
                          Icons.chevron_right,
                          color: AppColors.orangeColor,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ],
    );
  }
}

class HoverableServiceCard extends StatefulWidget {
  final VoidCallback onTap;
  final dynamic category;

  const HoverableServiceCard({
    super.key,
    required this.onTap,
    required this.category,
  });

  @override
  State<HoverableServiceCard> createState() => _HoverableServiceCardState();
}

class _HoverableServiceCardState extends State<HoverableServiceCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final hoverShadow = isHovered
        ? [
            BoxShadow(
              color: AppColors.orangeColor.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 1,
            )
          ]
        : null;

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform:
            isHovered ? (Matrix4.identity()..scale(1.05)) : Matrix4.identity(),
        decoration: BoxDecoration(
          boxShadow: hoverShadow,
        ),
        child: InkWell(
          onTap: widget.onTap,
          child: ServiceItemCard(
            category: widget.category,
          ),
        ),
      ),
    );
  }
}

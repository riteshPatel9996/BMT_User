import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/task_card.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Custom ScrollBehavior to prevent macOS trackpad horizontal scroll navigation
class _PreventNavigationScrollBehavior extends ScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };

  @override
  Widget buildOverscrollIndicator(
      BuildContext context, Widget child, ScrollableDetails details) {
    // Prevent overscroll effects that might trigger navigation
    return child;
  }

  @override
  Widget buildScrollbar(
      BuildContext context, Widget child, ScrollableDetails details) {
    // Use a custom scrollbar that doesn't interfere with gestures
    return Scrollbar(
      controller: details.controller,
      child: child,
    );
  }
}

class ServiceCategoryBar extends ConsumerStatefulWidget {
  const ServiceCategoryBar({super.key});

  @override
  ConsumerState<ServiceCategoryBar> createState() => _ServiceCategoryBarState();
}

class _ServiceCategoryBarState extends ConsumerState<ServiceCategoryBar>
    with SingleTickerProviderStateMixin {
  static const List<String> categories = [
    'Self Care',
    'Salon & Spa',
    'Electricals',
    'Carpentry & plumbing',
  ];

  int selectedIndex = 0;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  double _getHorizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) {
      return width * 0.1;
    } else if (width > 800) {
      return width * 0.05;
    }
    return 16.0;
  }

  double _getCardWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) {
      return width * 0.16;
    } else if (width > 800) {
      return width * 0.25;
    } else if (width > 600) {
      return width * 0.35;
    }
    return width * 0.7;
  }

  double _getCardHeight(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) {
      return 250;
    } else if (width > 800) {
      return 230;
    } else if (width > 600) {
      return 220;
    }
    return 200;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final cardHeight = _getCardHeight(context);

    if (isMobile) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMobileCategoryChips(),
          verticalSpaceMedium,
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.24,
            child: TabBarView(
              controller: _tabController,
              physics: const BouncingScrollPhysics(),
              children: List.generate(
                categories.length,
                (index) => _buildTaskList(cardHeight, true),
                growable: false,
              ),
            ),
          ),
        ],
      );
    }

    return DefaultTabController(
      length: categories.length,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TabBar(
                  controller: _tabController,
                  labelColor: Colors.white,
                  unselectedLabelColor: const Color(0xFF6A6A6A),
                  indicator: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelStyle:
                      appTextTheme.displayMedium?.copyWith(fontSize: kIsWeb ? 22 : 22.sp),
                  unselectedLabelStyle:
                      appTextTheme.displayMedium?.copyWith(fontSize: kIsWeb ? 22 : 22.sp),
                  isScrollable: MediaQuery.of(context).size.width < 800,
                  tabs: categories
                      .map((category) => Tab(text: category))
                      .toList(growable: false),
                ),
              ),
            ),
            verticalSpaceMediumLarge,
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.35,
              child: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(
                  categories.length,
                  (index) => _buildTaskList(cardHeight, false),
                  growable: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileCategoryChips() {
    return kIsWeb
        ? ScrollConfiguration(
            behavior: _PreventNavigationScrollBehavior(),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(categories.length, (index) {
                  final isSelected = index == selectedIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedIndex = index);
                      _tabController.animateTo(index);
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        border: Border.all(color: AppColors.primary),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        categories[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.primary,
                          fontSize: kIsWeb ? 18 : 18.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: List.generate(categories.length, (index) {
                final isSelected = index == selectedIndex;
                return GestureDetector(
                  onTap: () {
                    setState(() => selectedIndex = index);
                    _tabController.animateTo(index);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      border: Border.all(color: AppColors.primary),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      categories[index],
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.primary,
                        fontSize: kIsWeb ? 18 : 18.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
  }

  Widget _buildTaskList(double cardHeight, bool isMobile) {
    final ScrollController scrollController = ScrollController();
    final cardWidth = _getCardWidth(context);
    final isWeb = kIsWeb;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 70),
          child: isWeb && !isMobile
              ? Listener(
                  onPointerDown: (_) {
                    // Allow pointer down events to be processed normally
                  },
                  onPointerMove: (PointerMoveEvent event) {
                    // This will handle the drag regardless if another pointer is down
                    if (scrollController.hasClients) {
                      final double delta = event.delta.dx;
                      // Apply the scroll effect only if there's a significant movement
                      if (delta.abs() > 0.5) {
                        scrollController.position.jumpTo(
                          (scrollController.position.pixels - delta).clamp(
                            0.0,
                            scrollController.position.maxScrollExtent,
                          ),
                        );
                      }
                    }
                  },
                  behavior:
                      HitTestBehavior.opaque, // Ensures all events are captured
                  child: _buildScrollableList(
                      scrollController, isMobile, cardWidth),
                )
              : _buildScrollableList(scrollController, isMobile, cardWidth),
        ),
        // Only show navigation buttons on larger screens
        if (MediaQuery.of(context).size.width > 600) ...[
          // Left Navigation Button
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton(
                color: AppColors.primary,
                icon: const Icon(Icons.arrow_back_ios_rounded, size: 24),
                onPressed: () {
                  final double currentOffset = scrollController.offset;
                  final double targetOffset = currentOffset - cardWidth;
                  scrollController.animateTo(
                    targetOffset.clamp(
                        0.0, scrollController.position.maxScrollExtent),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ),
          ),
          // Right Navigation Button
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton(
                color: AppColors.primary,
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 24),
                onPressed: () {
                  final double currentOffset = scrollController.offset;
                  final double targetOffset = currentOffset + cardWidth;
                  scrollController.animateTo(
                    targetOffset.clamp(
                        0.0, scrollController.position.maxScrollExtent),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildScrollableList(
      ScrollController scrollController, bool isMobile, double cardWidth) {
    if (isMobile) {
      return kIsWeb
          ? ScrollConfiguration(
              behavior: _PreventNavigationScrollBehavior(),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(10, (index) {
                    return const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: TaskCard(
                        isMobile: true,
                        isDiscounted: false,
                      ),
                    );
                  }),
                ),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(10, (index) {
                  return Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: TaskCard(
                      isMobile: true,
                      isDiscounted: false,
                      service: ServiceModel(
                        id: index,
                        name: 'Express Delivery',
                        description: 'Description $index',
                        price: index * 100,
                        imageUrl: null,
                      ),
                    ),
                  );
                }),
              ),
            );
    }

    return kIsWeb
        ? ScrollConfiguration(
            behavior: _PreventNavigationScrollBehavior(),
            child: ListView.separated(
              controller: scrollController,
              scrollDirection: Axis.horizontal,
              itemCount: 10,
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) => SizedBox(
                width: cardWidth,
                child: const TaskCard(
                  isMobile: false,
                  isDiscounted: false,
                  color: Colors.white,
                ),
              ),
              separatorBuilder: (BuildContext context, int index) {
                return SizedBox(
                    width: MediaQuery.of(context).size.width > 800 ? 16 : 8);
              },
            ),
          )
        : ListView.separated(
            controller: scrollController,
            scrollDirection: Axis.horizontal,
            itemCount: 10,
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) => SizedBox(
              width: cardWidth,
              child: TaskCard(
                isMobile: false,
                isDiscounted: false,
                color: Colors.white,
                service: ServiceModel(
                  id: index,
                  name: 'Express Delivery',
                  description: 'Description $index',
                  price: index * 100,
                  imageUrl: null,
                ),
              ),
            ),
            separatorBuilder: (BuildContext context, int index) {
              return SizedBox(
                  width: MediaQuery.of(context).size.width > 800 ? 16 : 8);
            },
          );
  }
}

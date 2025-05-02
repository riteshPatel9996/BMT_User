import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/task_card.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ServiceCategoryBar extends ConsumerStatefulWidget {
  const ServiceCategoryBar({super.key});

  @override
  ConsumerState<ServiceCategoryBar> createState() => _ServiceCategoryBarState();
}

class _ServiceCategoryBarState extends ConsumerState<ServiceCategoryBar> with SingleTickerProviderStateMixin {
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
    final isMobileDevice = ref.watch(checkDeviceProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final cardHeight = _getCardHeight(context);
    
    if (isMobile) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMobileCategoryChips(),
          verticalSpaceRegular,
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.27,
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
        padding:
            EdgeInsets.symmetric(horizontal: _getHorizontalPadding(context)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: isMobileDevice ? Colors.white : const Color(0XFFF2F2F2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary),
                ),
                labelStyle: appTextTheme.titleMedium?.copyWith(
                  color: const Color(0XFFF2F2F2),
                  fontSize: isMobileDevice ? 18 : null,
                ),
                unselectedLabelStyle: appTextTheme.displayMedium?.copyWith(
                  fontSize: isMobileDevice ? 18 : null,
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorPadding: const EdgeInsets.symmetric(horizontal: 4),
                isScrollable: MediaQuery.of(context).size.width < 800,
                tabs: categories
                    .map((category) => _buildTab(category))
                    .toList(growable: false),
              ),
            ),
            verticalSpaceRegular,
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.4,
              child: TabBarView(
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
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
                  color: isSelected ? Colors.white : const Color(0xFF61007D),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTab(String category) {
    return Tab(
      text: category,
    );
  }

  Widget _buildTaskList(double cardHeight, bool isMobile) {
    final ScrollController scrollController = ScrollController();
    final cardWidth = _getCardWidth(context);
    return Stack(
      clipBehavior: Clip.antiAlias,
      children: [
        ListView.separated(
          controller: scrollController,
          scrollDirection: Axis.horizontal,
          itemCount: 10,
          padding: const EdgeInsets.only(left: 16),
          itemBuilder: (context, index) => Padding(
            padding: EdgeInsets.only(
              right: index == 9 ? 16 : 0,
            ),
            child: SizedBox(
              width: isMobile
                  ? MediaQuery.of(context).size.width * 0.40
                  : cardWidth + 30,
              height: 100,
              child: const TaskCard(isDiscounted: false),
            ),
          ),
          separatorBuilder: (BuildContext context, int index) {
            return SizedBox(
                width: MediaQuery.of(context).size.width > 800 ? 16 : 8);
          },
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
                icon: const Icon(Icons.arrow_back_ios_rounded),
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
                icon: const Icon(Icons.arrow_forward_ios_rounded),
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
}

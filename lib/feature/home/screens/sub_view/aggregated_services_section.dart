import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/models/home_data_model.dart';
import 'package:bookmytask/feature/home/widgets/task_card.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AggregatedServicesSection extends ConsumerStatefulWidget {
  const AggregatedServicesSection({
    required this.section,
    super.key,
  });
  final HomeSectionModel section;

  @override
  ConsumerState<AggregatedServicesSection> createState() => _AggregatedServicesSectionState();
}

class _AggregatedServicesSectionState extends ConsumerState<AggregatedServicesSection>
    with SingleTickerProviderStateMixin {
  int selectedIndex = 0;
  late final TabController _tabController;
  List<String> filterTitles = [];
  List<String> filterKeys = [];

  @override
  void initState() {
    super.initState();
    _initializeFilters();
  }

  void _initializeFilters() {
    // Extract unique tags from items instead of using filter titles
    final Set<String> uniqueTags = {};
    
    widget.section.items?.forEach((item) {
      final data = item.data;
      if (data?.tags != null) {
        uniqueTags.addAll(data!.tags!);
      }
    });
    
    filterKeys = uniqueTags.toList()..sort();
    
    // Create display titles from filter keys (you can customize this mapping)
    filterTitles = filterKeys.map((key) => _getDisplayTitle(key)).toList();
    
    // Initialize tab controller
    _tabController = TabController(length: filterTitles.length, vsync: this);
  }

  String _getDisplayTitle(String filterKey) {
    // Convert filter key to display title
    switch (filterKey) {
      case 'pest_cleaning':
        return 'Pest And Cleaning';
      case 'electrical_plumbing':
        return 'Electrical And Plumbing';
      default:
        // Convert snake_case to Title Case
        return filterKey.split('_').map((word) => 
          word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : ''
        ).join(' ');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _navigateToTaskCategory(BuildContext context, ServiceModel service) {
    if (service.id == null) {
      return;
    }

    final categoryIds = service.categoryIds;
    final categoryId = (categoryIds != null && categoryIds.isNotEmpty) 
        ? categoryIds.first 
        : 1; // Default category ID

    context.router.push(TaskCategoriesRoute(
      categoryId: categoryId,
      serviceId: service.id,
    ));
  }

  List<ServiceModel> _getServicesForFilter(String filterKey) {
    return widget.section.items
        ?.where((item) {
          final data = item.data;
          if (data == null) return false;
          
          // Check if the item has the matching tag
          final tags = data.tags;
          if (tags == null || tags.isEmpty) return false;
          
          return tags.contains(filterKey);
        })
        .map((item) {
          final data = item.data;
          if (data == null) return ServiceModel();
          
          final service = data.service ?? ServiceModel();
          
          // Create ServiceModel with correct service ID and category IDs
          return ServiceModel(
            id: data.serviceId ?? service.id,
            name: service.name,
            description: service.description,
            imageUrl: service.imageUrl,
            price: service.price,
            startingPrice: service.startingPrice,
            discountType: service.discountType,
            discountValue: service.discountValue,
            finalPrice: service.finalPrice,
            membershipName: service.membershipName,
            pricingType: service.pricingType,
            createdAt: service.createdAt,
            updatedAt: service.updatedAt,
            categories: service.categories,
            categoryIds: service.categories?.cast<int>(),
            unitType: service.unitType,
            unitQuantity: service.unitQuantity,
            avgDurationBookingDetails: service.avgDurationBookingDetails,
            enabled: service.enabled,
            isHappyHour: service.isHappyHour,
            happyHourDiscount: service.happyHourDiscount,
          );
        })
        .toList() ?? [];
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
    final isMobile = ref.watch(checkDeviceProvider);
    final cardHeight = _getCardHeight(context);

    if (filterTitles.isEmpty) {
      return const SizedBox.shrink();
    }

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
              children: filterKeys.map((filterKey) => 
                _buildTaskList(cardHeight, true, filterKey)).toList(),
            ),
          ),
        ],
      );
    }

    return DefaultTabController(
      length: filterTitles.length,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: _getHorizontalPadding(context)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                  labelStyle: appTextTheme.displayMedium?.copyWith(fontSize: 22),
                  unselectedLabelStyle: appTextTheme.displayMedium?.copyWith(fontSize: 22),
                  isScrollable: MediaQuery.of(context).size.width < 800,
                  tabs: filterTitles.map((title) => Tab(text: title)).toList(),
                ),
              ),
            ),
            verticalSpaceMediumLarge,
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.35,
              child: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: filterKeys.map((filterKey) => 
                  _buildTaskList(cardHeight, false, filterKey)).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileCategoryChips() {
    return filterTitles.length <= 3
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(filterTitles.length, (index) {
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
                    filterTitles[index],
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              );
            }),
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: List.generate(filterTitles.length, (index) {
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
                      filterTitles[index],
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
  }

  Widget _buildTaskList(double cardHeight, bool isMobile, String filterKey) {
    final services = _getServicesForFilter(filterKey);
    
    if (services.isEmpty) {
      return Center(
        child: Text(
          'No services available',
          style: appTextTheme.bodyMedium?.copyWith(color: Colors.grey),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 0),
      child: Row(
        children: services.map((service) {
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => _navigateToTaskCategory(context, service),
              child: TaskCard(
                isMobile: isMobile,
                isDiscounted: service.discountValue != null && service.discountValue! > 0,
                service: service,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

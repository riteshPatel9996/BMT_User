import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/feature/enquiry/enquiry_widget.dart';
import 'package:bookmytask/feature/home/providers/search_provider.dart';
import 'package:bookmytask/feature/home/widgets/discount_sercvices_widget.dart';
import 'package:bookmytask/feature/service/web_widgets/bmt_assurance.dart';
import 'package:bookmytask/feature/service/web_widgets/club_category_card.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/providers/tags_provider.dart';
import 'package:bookmytask/feature/task/screens/web/web_task_details_page.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../home/widgets/app_promotion.dart';
import '../../task/widgets/task_category_filter.dart';

class ServiceBody extends ConsumerStatefulWidget {
  ServiceBody(
      {required this.categoryName, required this.categoryId, super.key});
  int categoryId;
  String categoryName;
  @override
  ConsumerState<ServiceBody> createState() => _ServiceBodyState();
}

class _ServiceBodyState extends ConsumerState<ServiceBody> {
  final Map<int, bool> _loadingStates = {};
  
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return isTablet
        ? _buildTabletLayout()
        : _buildDesktopLayout(
            isMobile, isTablet, widget.categoryId, widget.categoryName);
  }

  Widget _buildTabletLayout() {
    return Column(
      children: [
        const TaskCategoryFilterWidget(),
        verticalSpaceRegular,
        _buildServiceSection(widget.categoryId, widget.categoryName),
      ],
    );
  }

  Widget _buildDesktopLayout(
      bool isMobile, bool isTablet, int categoryId, String categoryName) {
    final tagsAsync = ref.watch(tagsProvider);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: isMobile
                  ? 16
                  : isTablet
                      ? 0
                      : 121),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: tagsAsync.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stackTrace) =>
                      Text('Error: ${error.toString()}'),
                  data: (tags) => Column(
                    children: tags.map((tag) {
                      final index = tags.indexOf(tag);
                      return Column(
                        children: [
                          _buildNavItem(
                              tag.icon ?? Icons.local_offer, tag.name, tag.id),
                          if (index < tags.length - 1) verticalSpaceMedium,
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
              horizontalSpaceMedium,
              Expanded(
                child: _buildServiceSection(categoryId, categoryName),
              ),
            ],
          ),
        ),
        verticalSpaceLarge120,
        Align(
          alignment: Alignment.center,
          child: Text(
            "Looking for Something Else?",
            textAlign: TextAlign.center,
            style: appTextTheme.titleLarge?.copyWith(fontSize: 32),
          ),
        ),
        verticalSpaceMediumLarge,
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: isMobile
                  ? 16
                  : isTablet
                      ? 0
                      : 121),
          child: const DiscountServicesWidget(),
        ),
        verticalSpaceLarge120,
        const AppPromotion(),
        verticalSpaceLarge120,
      ],
    );
  }

  Widget _buildServiceSection(int categoryId, String categoryName) {
    final selectedTagId = ref.watch(selectedTagProvider);
    final selectedSearchResult = ref.watch(selectedSearchResultProvider);

    // Pass null for "All" tag, otherwise pass the actual tag ID
    final tagIdToPass = (selectedTagId == null || selectedTagId == allTagId)
        ? null
        : selectedTagId;

    final servicesAsync = ref.watch(fetchServicesAndPackageProvider(
        (categoryId: categoryId, tagId: tagIdToPass)));
    final tagsAsync = ref.watch(tagsProvider);

    String navTitle = "All";
    IconData? navIcon;
    tagsAsync.whenData((tags) {
      final selectedTag = tags.firstWhere(
        (tag) => tag.id == selectedTagId,
        orElse: () => tags.first,
      );
      navTitle = selectedTag.name;
      navIcon = selectedTag.icon;
    });

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    navIcon ?? Icons.local_offer,
                    color: AppColors.primary,
                    size: 16,
                  ),
                  horizontalSpaceTiny,
                  Text(
                    navTitle,
                    style: (appTextTheme.displaySmall)?.copyWith(
                      fontSize: 12,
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
                  )),
                ],
              ),
              verticalSpaceMedium,
              // Make services list scrollable while keeping tags static
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8, // 70% of screen height
                ),
                child: servicesAsync.when(
                  data: (services) {
                    if (services.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text('No services found for this category'),
                        ),
                      );
                    }

                    // Filter services based on selectedSearchResult
                    List<ServiceModel> filteredServices = services;
                    bool isFiltered = false;
                    if (selectedSearchResult != null) {
                      final searchType = selectedSearchResult['type'] as String?;
                      final searchId = selectedSearchResult['id'] as int?;
                      
                      if (searchType != null && searchId != null) {
                        filteredServices = services.where((service) {
                          if (searchType == 'service') {
                            return service.id == searchId;
                          } else if (searchType == 'package') {
                            return service.id == searchId;
                          }
                          return false;
                        }).toList();
                        isFiltered = true;
                      }
                    }

                    if (filteredServices.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text('No matching service found'),
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ListView.separated(
                            itemCount: filteredServices.length,
                            itemBuilder: (context, index) {
                              final service = filteredServices[index];
                              return _buildServiceCardWithTitle(service);
                            },
                            separatorBuilder: (context, index) => verticalSpaceMedium,
                          ),
                        ),
                      ],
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
        ),
        horizontalSpaceMedium,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "$categoryName in Mumbai",
                style: appTextTheme.titleMedium?.copyWith(
                  fontSize: 24,
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMediumLarge,
              Container(
                height: 307,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  image: const DecorationImage(
                    fit: BoxFit.cover,
                    image: AssetImage(AppPaths.carPersonIcon),
                  ),
                ),
              ),
              verticalSpaceMedium,
              const BmTaskAssuranceCardWeb(),
              verticalSpaceMedium,
              const ClubCardCategory(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(IconData icon, String text, int tagId) {
    final selectedTagId = ref.watch(selectedTagProvider);
    bool isSelected = selectedTagId == tagId;

    return Column(
      children: [
        InkWell(
          onTap: () {
            ref.read(selectedTagProvider.notifier).state = tagId;
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    isSelected ? Colors.transparent : const Color(0xffCACACA),
              ),
              color: isSelected ? const Color(0xffCACACA) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : const Color(0xff6A6A6A),
                size: 24,
              ),
            ),
          ),
        ),
        verticalSpaceSmall,
        Text(
          text,
          style: appTextTheme.displaySmall
              ?.copyWith(color: const Color(0xff6A6A6A)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildServiceCardWithTitle(ServiceModel service) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (service.discountValue != null && service.discountValue != 0) ...[
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration:
                  getBoxDecorationByMembership(service.membershipName ?? ""),
              child: Text(
                service.discountType == "FLAT"
                    ? 'Flat ${service.discountValue ?? 0}% off'
                    : '${service.discountValue ?? 0}% Savings',
                style: appTextTheme.titleSmall?.copyWith(
                    fontSize: 15,
                    color: service.membershipName == "GENERAL"
                        ? Colors.white
                        : AppColors.primary),
              )),
          verticalSpaceRegular,
        ],
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xffCACACA)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (service.discountValue != null && service.discountValue != 0)
                verticalSpaceRegular,
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xffF2F2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name ?? "",
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary, fontSize: 18),
                    ),
                    if (service.categories != null &&
                        service.categories!.isNotEmpty) ...[
                      verticalSpaceTiny,
                      Text(
                        service.categories!.join(' / '),
                        style: appTextTheme.displaySmall?.copyWith(
                          fontSize: 10,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              verticalSpaceRegular,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: service.imageUrl != null && service.imageUrl!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: service.imageUrl!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[200],
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.primary,
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Image.asset(
                                AppPaths.carPersonIcon,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Image.asset(
                              AppPaths.carPersonIcon,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  horizontalSpaceRegular,
                  Expanded(
                      child: Column(
                    children: [
                      _buildServicePoint(service.description),
                      verticalSpaceSmall,
                      service.type == "PACKAGE"
                          ? const SizedBox.shrink()
                          : Align(
                              alignment: Alignment.bottomRight,
                              child: InkWell(
                                onTap: () {
                                  showDialog(
                                      context: context,
                                      builder: (context) {
                                        return WebTaskDetailsPage(
                                            service: service,
                                            categoryId: widget.categoryId);
                                      });
                                },
                                child: Text(
                                  "View details",
                                  style: appTextTheme.titleSmall?.copyWith(
                                      fontSize: 14,
                                      decoration: TextDecoration.underline),
                                ),
                              ),
                            )
                    ],
                  )),
                ],
              ),
              verticalSpaceRegular,
              const Divider(
                height: 0,
                color: AppColors.secondary,
              ),
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  service.pricingType == "DIRECT"
                      ? buildDirectPrice(service)
                      : buildStartingPrice(service),
                  Row(
                    children: [
                      InkWell(
                        onTap: () async {
                          if (service.packageSubtype == 'ENQUIRY') {
                      await enquireNow(
                        context,
                        ref,
                        serviceId: service.id ?? 0,
                        serviceName: service.name ?? '',
                        serviceDescription: service.description ?? '',
                        flowId: service.flowId ?? 0,
                      );
                    } else {
                      ref
                          .read(taskServiceProvider)
                          .addTask(service, widget.categoryId, context, ref);
                    }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            service.type == "PACKAGE"
                                ? "Book Package"
                                : service.packageSubtype == "ENQUIRY"
                                    ? "Enquire Now"
                                    : "Add task",
                            style: appTextTheme.labelMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildDirectPrice(ServiceModel service) {
    return RichText(
      text: TextSpan(
        style: appTextTheme.headlineSmall,
        children: [
          if (service.discountValue != null && service.discountValue != 0) ...[
            TextSpan(
              text: '₹${service.price ?? 0}',
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xffCACACA),
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const TextSpan(text: ' '),
          ],
          TextSpan(
            text: '₹${service.finalPrice?.toStringAsFixed(2)}',
            style: appTextTheme.bodyMedium?.copyWith(
            color: AppColors.primary,
    )
          ),
          // Duration part
          TextSpan(
            text: service.unitType != null && service.unitQuantity != null
                ? " / ${service.unitQuantity} ${service.unitQuantity == 1 ? service.unitType!.toLowerCase().replaceAll(RegExp(r's$'), '') : service.unitType!.toLowerCase()}"
                : "",
              style: appTextTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
              )
          )
        ],
      ),
    );
  }

  Widget buildStartingPrice(ServiceModel service) {
    return RichText(
      text: TextSpan(
        style: appTextTheme.headlineSmall,
        children: [
          TextSpan(
            text: 'Starting from ₹${service.startingPrice ?? 0}',
              style: appTextTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
              )

          ),
          // Duration part
        ],
      ),
    );
  }

  Widget _buildServicePoint(String? serviceDescription) {
    if (serviceDescription == null || serviceDescription.isEmpty) {
      return const SizedBox.shrink();
    }

    // Split by common delimiters like '-', '•', or newlines
    List<String> points = [];
    if (serviceDescription.contains('-')) {
      points = serviceDescription
          .split('-')
          .where((point) => point.trim().isNotEmpty)
          .toList();
    } else if (serviceDescription.contains('•')) {
      points = serviceDescription
          .split('•')
          .where((point) => point.trim().isNotEmpty)
          .toList();
    } else if (serviceDescription.contains('\n')) {
      points = serviceDescription
          .split('\n')
          .where((point) => point.trim().isNotEmpty)
          .toList();
    } else {
      // If no delimiters found, treat the whole description as a single point
      points = [serviceDescription];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: points.map((point) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 6), // align bullet vertically
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SelectableText(
                point.trim(),
                style: appTextTheme.headlineSmall?.copyWith(
                  fontSize: 14,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  getBoxDecorationByMembership(String membershipName) {
    switch (membershipName) {
      case "GENERAL":
        return BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF61007D),
                Color(0xFFB000E3),
              ],
            ),
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8));
      case "Club Members":
        return BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0XFFFFBB00),
              Color(0XFFFF9800),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(8),
        );
      case "Enterprise Solutions":
        return BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF61007D),
                Color(0xFFB000E3),
              ],
            ),
            color: AppColors.greyColor2,
            borderRadius: BorderRadius.circular(8));
    }
  }
}

class ServiceCardShimmer extends StatefulWidget {
  const ServiceCardShimmer({Key? key}) : super(key: key);

  @override
  State<ServiceCardShimmer> createState() => _ServiceCardShimmerState();
}

class _ServiceCardShimmerState extends State<ServiceCardShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutSine,
    ));
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: 3, // Show 3 shimmer cards
      itemBuilder: (context, index) => _buildShimmerCard(),
      separatorBuilder: (context, index) => const SizedBox(height: 16),
    );
  }

  Widget _buildShimmerCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Container(
                  height: 24,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: LinearGradient(
                      colors: [
                        Colors.grey.shade300,
                        Colors.grey.shade100,
                        Colors.grey.shade300,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                      begin: Alignment(_animation.value - 1, 0),
                      end: Alignment(_animation.value, 0),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),

            // Main content row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image placeholder
                AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          colors: [
                            Colors.grey.shade300,
                            Colors.grey.shade100,
                            Colors.grey.shade300,
                          ],
                          stops: const [0.0, 0.5, 1.0],
                          begin: Alignment(_animation.value - 1, 0),
                          end: Alignment(_animation.value, 0),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 16),
                // Content section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // First bullet point
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            height: 6,
                            width: 6,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              children: [
                                AnimatedBuilder(
                                  animation: _animation,
                                  builder: (context, child) {
                                    return Container(
                                      height: 14,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.grey.shade300,
                                            Colors.grey.shade100,
                                            Colors.grey.shade300,
                                          ],
                                          stops: const [0.0, 0.5, 1.0],
                                          begin: Alignment(
                                              _animation.value - 1, 0),
                                          end: Alignment(_animation.value, 0),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 4),
                                AnimatedBuilder(
                                  animation: _animation,
                                  builder: (context, child) {
                                    return Container(
                                      height: 14,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.grey.shade300,
                                            Colors.grey.shade100,
                                            Colors.grey.shade300,
                                          ],
                                          stops: const [0.0, 0.5, 1.0],
                                          begin: Alignment(
                                              _animation.value - 1, 0),
                                          end: Alignment(_animation.value, 0),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Second bullet point
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            height: 6,
                            width: 6,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              children: [
                                AnimatedBuilder(
                                  animation: _animation,
                                  builder: (context, child) {
                                    return Container(
                                      height: 14,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.grey.shade300,
                                            Colors.grey.shade100,
                                            Colors.grey.shade300,
                                          ],
                                          stops: const [0.0, 0.5, 1.0],
                                          begin: Alignment(
                                              _animation.value - 1, 0),
                                          end: Alignment(_animation.value, 0),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Third bullet point
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            height: 6,
                            width: 6,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              children: [
                                AnimatedBuilder(
                                  animation: _animation,
                                  builder: (context, child) {
                                    return Container(
                                      height: 14,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.grey.shade300,
                                            Colors.grey.shade100,
                                            Colors.grey.shade300,
                                          ],
                                          stops: const [0.0, 0.5, 1.0],
                                          begin: Alignment(
                                              _animation.value - 1, 0),
                                          end: Alignment(_animation.value, 0),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // View details placeholder
              ],
            ),
            const SizedBox(height: 16),
            // Divider
            Container(
              height: 1,
              width: double.infinity,
              color: Colors.grey.shade200,
            ),
            const SizedBox(height: 16),
            // Bottom section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return Container(
                      height: 20,
                      width: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: LinearGradient(
                          colors: [
                            Colors.grey.shade300,
                            Colors.grey.shade100,
                            Colors.grey.shade300,
                          ],
                          stops: const [0.0, 0.5, 1.0],
                          begin: Alignment(_animation.value - 1, 0),
                          end: Alignment(_animation.value, 0),
                        ),
                      ),
                    );
                  },
                ),
                AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return Container(
                      height: 36,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          colors: [
                            Colors.grey.shade300,
                            Colors.grey.shade100,
                            Colors.grey.shade300,
                          ],
                          stops: const [0.0, 0.5, 1.0],
                          begin: Alignment(_animation.value - 1, 0),
                          end: Alignment(_animation.value, 0),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/gradients.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/task/widgets/discounted_category_filter_widget.dart';
import 'package:bookmytask/feature/task/widgets/discounted_services_list.dart';
import 'package:bookmytask/feature/task/widgets/happy_hour_category_filter_widget.dart';
import 'package:bookmytask/feature/task/widgets/happy_hour_services.dart';
import 'package:bookmytask/feature/task/widgets/services_packages_list.dart';
import 'package:bookmytask/feature/task/widgets/task_category_filter.dart';
import 'package:bookmytask/feature/task/widgets/task_lisitng.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:bookmytask/feature/task/providers/tags_provider.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';

import '../../../core/provider/guest_login_provider.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/widgets/shimmer_base.dart';
import '../../bmt_club/provider/user_details_provider.dart';
import '../../service/web_widgets/bmt_assurance.dart';
import '../widgets/cart_icon_with_count.dart';

@RoutePage()
class TaskCategoriesPage extends ConsumerStatefulWidget {
  const TaskCategoriesPage(
      {required this.categoryId,
      this.isComeFromDiscountedServices = false,
      this.isComeFromHappyHourServices = false,
      this.serviceId,
      super.key});
  final int categoryId;
  final bool isComeFromDiscountedServices;
  final bool isComeFromHappyHourServices;
  final int? serviceId;

  @override
  ConsumerState<TaskCategoriesPage> createState() => _TaskCategoriesPageState();
}

class _TaskCategoriesPageState extends ConsumerState<TaskCategoriesPage> {
  @override
  Widget build(BuildContext context) {
    final selectedTagId = ref.watch(selectedTagProvider);
    final tagIdToPass = (selectedTagId == null || selectedTagId == allTagId)
        ? null
        : selectedTagId;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: ServicesListWidget(
          tagIdToPass: tagIdToPass,
          categoryId: widget.categoryId,
          isComeFromDiscountedServices: widget.isComeFromDiscountedServices,
          isComeFromHappyHourServices: widget.isComeFromHappyHourServices,
          serviceId: widget.serviceId),
    );
  }
}

class ServicesListWidget extends ConsumerStatefulWidget {
  const ServicesListWidget({
    super.key,
    required this.tagIdToPass,
    required this.categoryId,
    required this.isComeFromDiscountedServices,
    required this.isComeFromHappyHourServices,
    this.serviceId,
  });

  final int? tagIdToPass;
  final int categoryId;
  final bool isComeFromDiscountedServices;
  final bool isComeFromHappyHourServices;
  final int? serviceId;

  @override
  ConsumerState<ServicesListWidget> createState() => _ServicesListWidgetState();
}

class _ServicesListWidgetState extends ConsumerState<ServicesListWidget> {
  bool _showBenefitsCard = true;

  @override
  Widget build(BuildContext context) {
    final categoryDetails =
        ref.watch(categoryDetailsProvider(widget.categoryId));
    final userData = ref.watch(userDetailsProvider);

    return SafeArea(
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              categoryDetails.when(
                data: (category) => TaskCategoryAppBar(
                    category.name, widget.isComeFromDiscountedServices,
                    isComeFromHappyHourServices:
                        widget.isComeFromHappyHourServices),
                loading: () => TaskCategoryAppBar(
                    'Loading...', widget.isComeFromDiscountedServices,
                    isComeFromHappyHourServices:
                        widget.isComeFromHappyHourServices),
                error: (error, stack) => TaskCategoryAppBar(
                    'Error', widget.isComeFromDiscountedServices,
                    isComeFromHappyHourServices:
                        widget.isComeFromHappyHourServices),
              ),
              // Category Filter Bar
              widget.isComeFromDiscountedServices
                  ? const DiscountedTaskCategoryFilterWidget()
                  : widget.isComeFromHappyHourServices
                      ? const HappyHourCategoryFilterWidget()
                      : const TaskCategoryFilterWidget(),
              Expanded(
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(overscroll: false),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 80),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        verticalSpaceRegular,
                        SymmetricPadding.horizontal(
                          child: categoryDetails.when(
                            data: (category) => TaskCategoryBanner(
                                categoryImage: category.imageUrl),
                            loading: () => const TaskCategoryBanner(),
                            error: (error, stack) => const TaskCategoryBanner(),
                          ),
                        ),

                        verticalSpaceRegular,
                        const SymmetricPadding.horizontal(
                            child: BmTaskAssuranceCard()),
                        verticalSpaceRegular,
                        widget.isComeFromDiscountedServices
                            ? DiscountedServicesList(
                                categoryId: widget.categoryId)
                            : widget.isComeFromHappyHourServices
                                ? HappyHourServicesList(
                                    categoryId: widget.categoryId)
                                : ServicesList(
                                    serviceId: widget.serviceId,
                                    categoryId: widget.categoryId,
                                    tagId: widget.tagIdToPass),
                        AnotherServicesListings(
                            width: MediaQuery.of(context).size.width),
                        verticalSpaceLarge,
                        // DemandTaskWidget(
                        //   services: const [],
                        // ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          userData.when(
              data: (user) {
                final isGeneralOrNoMembership = user?.membership == null ||
                    user?.membership?.name == "GENERAL";

                if (isGeneralOrNoMembership && _showBenefitsCard) {
                  return _BookMyTaskBenfietsCard(
                    onDismiss: () {
                      setState(() {
                        _showBenefitsCard = false;
                      });
                    },
                  );
                }
                return const SizedBox.shrink();
              },
              error: (er, st) =>
                  const Text("User membership Issue! Will fix it"),
              loading: () => const SizedBox.shrink())
        ],
      ),
    );
  }
}

class _BookMyTaskBenfietsCard extends ConsumerWidget {
  const _BookMyTaskBenfietsCard({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned(
      left: 16.w,
      right: 16.w,
      bottom: 10,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: Gradients.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Save With',
                                style: appTextTheme.bodyMedium
                                    ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp)),
                            verticalSpaceSmall,
                            SvgPicture.asset(
                              SvgPaths.bookMyTaskClubIcon,
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          if (AuthGuard.requireAuth(context, ref)) {
                            context.router.push(const BmtClubRoute());
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 11.h,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Explore 32+ benefits',
                                style: appTextTheme.titleSmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              horizontalSpaceSmall,
                              const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white,
                                size: 13,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: -8,
            top: -8,
            child: InkWell(
                onTap: onDismiss,
                child: SvgPicture.asset(SvgPaths.crossIcon,
                    height: 16, width: 16)),
          ),
        ],
      ),
    );
  }
}

class TaskCategoryBanner extends StatelessWidget {
  const TaskCategoryBanner({super.key, this.categoryImage});
  final String? categoryImage;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 188,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: CachedNetworkImage(
        imageUrl: categoryImage ??
            'https://cdn.pixabay.com/photo/2015/11/06/15/14/service-1028805_640.jpg',
        fit: BoxFit.cover,
        placeholder: (context, url) => ShimmerBase(
          child: Container(
            color: AppColors.thirdColor,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
        errorWidget: (context, url, error) => Image.network(
          'https://cdn.pixabay.com/photo/2015/11/06/15/14/service-1028805_640.jpg',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class TaskCategoryAppBar extends ConsumerWidget {
  const TaskCategoryAppBar(this.categoryName, this.isComeFromDiscountedServices,
      {super.key,
      this.comeFromCart = false,
      this.isComeFromHappyHourServices = false});
  final String categoryName;
  final bool comeFromCart;
  final bool isComeFromDiscountedServices;
  final bool isComeFromHappyHourServices;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.only(
        left: 16,
        right: 16,
        top: 22,
        bottom: 8,
      ),
      child: Row(
        children: [
          Row(
            children: [
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(
                  Icons.arrow_back_ios,
                  size: 15,
                  color: AppColors.secondary,
                ),
              ),
              horizontalSpaceSmall,
              isComeFromDiscountedServices
                  ? Text("Today’s discounted tasks",
                      style: appTextTheme.titleSmall)
                  : isComeFromHappyHourServices
                      ? Text("Happy Hour deals", style: appTextTheme.titleSmall)
                      : Text(
                          comeFromCart
                              ? "Your task list"
                              : '$categoryName in Mumbai',
                          style: appTextTheme.titleSmall),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              CartIconWithCount(comeFromCart: comeFromCart),
              horizontalSpaceMedium,
              InkWell(
                onTap: () {
                  // final currentRoute = context.router.current.name;
                  // if (currentRoute != ProfileRoute.name) {
                  //   context.router.replaceAll([const ProfileRoute()]);
                  // }
                  if (AuthGuard.requireAuth(context, ref)) {
                    context.router.push(BottomNavBarRoute(currentIndex: 2));
                  }
                  // context.router.push(BottomNavBarRoute(currentIndex: 2));
                },
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FilterCategory {
  final String label;
  final bool isSelected;
  final IconData icon;

  const FilterCategory({
    required this.label,
    required this.isSelected,
    required this.icon,
  });

  FilterCategory copyWith({
    String? label,
    bool? isSelected,
    IconData? icon,
  }) {
    return FilterCategory(
      label: label ?? this.label,
      isSelected: isSelected ?? this.isSelected,
      icon: icon ?? this.icon,
    );
  }
}

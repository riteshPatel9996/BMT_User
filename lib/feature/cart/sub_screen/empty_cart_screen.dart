import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/home/widgets/app_promotion.dart';
import 'package:bookmytask/feature/home/widgets/task_card.dart';
import 'package:bookmytask/feature/home/widgets/today_disocunted_services.dart';
import 'package:bookmytask/feature/home/widgets/top_nav_bar_web.dart';
import 'package:bookmytask/feature/home/widgets/web_footer_section.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/task/screens/task_category_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/router/app_router.gr.dart';
import '../../task/providers/selected_discount_category_provider.dart';
import '../../task/providers/selected_happy_hour_category_provider.dart';
import '../../task/providers/best_selling_services_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class EmptyCartPage extends ConsumerWidget {
  const EmptyCartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: kIsWeb
            ? Column(
                children: [
                  const TopNavBarWeb(),
                  verticalSpaceMediumLarge,
                  const ProfileSubHeaderCommon(),
                  verticalSpaceMediumLarge,
                  isDesktop
                      ? _buildDesktopLayout(context, ref)
                      : _buildMobileLayoutWeb(context, ref),
                ],
              )
            : _buildMobileLayout(context, ref),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 121),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: _buildSuccessMessage(context, ref, isDesktop: true),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: _buildBestSellingServicesCard(ref),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            verticalSpaceLarge,
            const AppPromotion(),
            verticalSpaceLarge100,
            const WebFooterSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayoutWeb(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 121),
              child: _buildSuccessMessage(context, ref, isDesktop: false),
            ),
            verticalSpaceLarge,
            const AppPromotion(),
            verticalSpaceLarge100,
            const WebFooterSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const TaskCategoryAppBar("Your task list", false,
                    comeFromCart: true),
                verticalSpaceLargest,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildSuccessMessage(context, ref, isDesktop: false),
                ),
                verticalSpaceLargest,
                const TodayDiscountedServices(
                  isComeFromCart: true,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildExploreButton(context, ref, isWeb: false),
        ),
        verticalSpaceSemiLarge,
      ],
    );
  }

  Widget _buildSuccessMessage(BuildContext context, WidgetRef ref,
      {required bool isDesktop}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(SvgPaths.bmtassurance),
        verticalSpaceSmall,
        Center(
          child: Text(
            'Good job!',
            style: appTextTheme.titleLarge?.copyWith(
              fontSize: kIsWeb ? 48 : 48.sp,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        verticalSpaceMedium,
        Text(
          'Looks like all you\'ve \n completed all your tasks!',
          textAlign: TextAlign.center,
          style: appTextTheme.bodyMedium?.copyWith(
            color: AppColors.secondary,
          ),
          overflow: TextOverflow.visible,
          maxLines: 2,
        ),
        verticalSpaceMedium,
        if (isDesktop)
          SymmetricPadding(
            child: _buildExploreButton(context, ref, isWeb: true),
          )
        else
          _buildExploreButton(context, ref, isWeb: false),
      ],
    );
  }

  Widget _buildExploreButton(BuildContext context, WidgetRef ref,
      {required bool isWeb}) {
    return SizedBox(
      width: isWeb ? null : double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        onPressed: () {
          final isDesktop =
              ResponsiveBreakpoints.of(context).largerThan(TABLET);
          ref.read(selectedHappyHourCategoryProvider.notifier).state = null;
          ref.read(selectedDiscountedCategoryProvider.notifier).state = null;
          
          if (isWeb && isDesktop) {
            context.router.push(
              TaskCategoriesWebRoute(
                categoryId: 0,
                isComeFromHappyHourServices: true,
              ),
            );
          } else {
            context.router.push(
              TaskCategoriesRoute(
                categoryId: 0,
                isComeFromHappyHourServices: true,
              ),
            );
          }
        },
        child: Text(
          'Explore happy hour deals',
          style: appTextTheme.bodyMedium,
        ),
      ),
    );
  }

  Widget _buildBestSellingServicesCard(WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Tasks often booked together",
            style: appTextTheme.bodyMedium?.copyWith(
              fontSize: kIsWeb ? 24 : 24.sp,
              color: AppColors.primary,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          verticalSpaceMedium,
          SizedBox(
            height: 240,
            child: _buildBestSellingServicesList(ref),
          ),
        ],
      ),
    );
  }

  Widget _buildBestSellingServicesList(WidgetRef ref) {
    final bestSellingServicesAsync = ref.watch(bestSellingServicesProvider);
    return bestSellingServicesAsync.when(
      data: (services) {
        if (services == null || services.isEmpty) {
          return const SizedBox.shrink();
        }
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          scrollDirection: Axis.horizontal,
          itemCount: services.length > 10 ? 10 : services.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(right: kIsWeb ? 8 : 16),
              child: SizedBox(
                width: 160,
                height: 240,
                child: ClipRect(
                  child: TaskCard(
                    isMobile: kIsWeb ? false : true,
                    addIcon: true,
                    isDiscounted: false,
                    service: services[index],
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      ),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }
}

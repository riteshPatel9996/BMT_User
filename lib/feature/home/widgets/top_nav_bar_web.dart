import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/guest_login_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/utility/url_launcher_utility.dart';
import 'package:bookmytask/feature/request_a_service/widgets/request_service_web_modal.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:bookmytask/feature/task/providers/selected_happy_hour_category_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';

class TopNavBarWeb extends ConsumerWidget {
  const TopNavBarWeb({super.key, this.aboutUs = false});
  final bool? aboutUs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF61007D),
            Color(0xFFB000E3),
          ],
          stops: [0.0, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile
            ? 20
            : isTablet
                ? 50
                : 121,
        vertical: 8,
      ),
      child: isMobile
          ? _buildMobileLayout(context, ref)
          : _buildWebLayout(context, isTablet, ref),
    );
  }

  Widget _buildMobileLayout(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => _showMobileMenu(context, ref),
        ),
        _buildContactIcons(context),
      ],
    );
  }

  Widget _buildWebLayout(BuildContext context, bool isTablet, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showCompactContact = constraints.maxWidth < 800;
        final navWidth =
            constraints.maxWidth * (showCompactContact ? 0.7 : 0.6);

        return Row(
          children: [
            InkWell(
              onTap: aboutUs == true
                  ? () {
                      _handleRequestAService(context, ref);
                    }
                  : null,
              child: SizedBox(
                width: navWidth,
                child: aboutUs == true
                    ? Text(
                        "Request a Service",
                        style: appTextTheme.bodySmall?.copyWith(
                          color: Colors.white,
                          fontSize: isTablet ? 14 : 18,
                        ),
                      )
                    : _buildNavigationSection(isTablet, context, ref),
              ),
            ),
            if (isTablet) const Spacer(),
            if (!isTablet) const Spacer(),
            if (!isTablet)
              showCompactContact
                  ? _buildContactIcons(context)
                  : _buildContactInfo(context)
            else
              _buildContactIcons(context),
          ],
        );
      },
    );
  }

  Widget _buildNavigationSection(
      bool isTablet, BuildContext context, WidgetRef ref) {
    final navigationItems = [
      // 'Enterprise',
      'Bulk Deals',
      'Request a Service',
      'BMT Goals',
    ];

    final navigationRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: navigationItems
          .map((text) => _buildTopNavLink(text, isTablet, context, ref))
          .toList(),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: navigationRow,
    );
  }

  Widget _buildContactInfo(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {
            const phoneNumber = '+91180030005149';
            UrlLauncherUtility.launchBookMyTaskPhoneCall(context, phoneNumber);
          },
          child: _buildContactItem(
            icon: Icons.phone_outlined,
            text: '1800 3000 5149',
          ),
        ),
        horizontalSpaceMedium,
        InkWell(
          onTap: () {
            UrlLauncherUtility.launchBookMyTaskWhatsApp(context);
          },
          child: _buildContactItem(
            icon: Icons.chat_bubble_outline,
            text: 'Chat with us',
          ),
        ),
      ],
    );
  }

  Widget _buildContactIcons(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {
            const phoneNumber = '+91180030005149';
            UrlLauncherUtility.launchBookMyTaskPhoneCall(context, phoneNumber);
          },
          child: const Icon(
            Icons.phone_outlined,
            color: Colors.white,
          ),
        ),
        horizontalSpaceRegular,
        InkWell(
          onTap: () {
            UrlLauncherUtility.launchBookMyTaskWhatsApp(context);
          },
          child: const Icon(
            Icons.chat_bubble_outline,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String text,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildContactIconButton(icon),
        horizontalSpaceSmall,
        Text(
          text,
          style: appTextTheme.bodySmall?.copyWith(
            color: Colors.white,
            fontSize: kIsWeb ? 18 : 18.sp,
            height: 1.2, // Line height = 120%
            letterSpacing: 0.0,
          ),
        ),
      ],
    );
  }

  Widget _buildContactIconButton(IconData icon) {
    return Icon(
      icon,
      color: Colors.white,
    );
  }

  Widget _buildTopNavLink(
      String text, bool isTablet, BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: TextButton(
        style: TextButton.styleFrom(
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () {
          if (text == 'Request a Service') {
            _handleRequestAService(context, ref);
          } else if (text == 'BMT Goals') {
            _handleBMTGoals(context, ref);
          } else if (text == 'Bulk Deals') {
            _handleBulkDeals(context, ref);
          }
        },
        child: Text(
          text,
          style: appTextTheme.bodySmall?.copyWith(
            color: Colors.white,
            fontSize: isTablet ? 14 : 18,
          ),
        ),
      ),
    );
  }

  void _showMobileMenu(BuildContext context, WidgetRef ref) {
    final menuItems = [
      // 'Enterprise',
      'Bulk Deals',
      'Request a Service',
      'BMT Goals',
    ];

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: menuItems
              .map((item) => ListTile(
                    title: Text(item),
                    onTap: () {
                      Navigator.pop(context);
                      if (item == 'Request a Service') {
                        _handleRequestAService(context, ref);
                      } else if (item == 'BMT Goals') {
                        _handleBMTGoals(context, ref);
                      } else if (item == 'Bulk Deals') {
                        _handleBulkDeals(context, ref);
                      }
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _handleRequestAService(BuildContext context, WidgetRef ref) {
    if (AuthGuard.requireAuth(context, ref)) {
      showDialog(
        context: context,
        builder: (context) => const RequestServiceWebModal(),
      );
    }
  }

  void _handleBMTGoals(BuildContext context, WidgetRef ref) {
    if (AuthGuard.requireAuth(context, ref)) {
      context.router.push(AboutRoute(initialTabIndex: 2));
    }
  }

  void _handleBulkDeals(BuildContext context, WidgetRef ref) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    ref.read(selectedDiscountedCategoryProvider.notifier).state = null;
    ref.read(selectedHappyHourCategoryProvider.notifier).state = null;
    
    if (isDesktop) {
      context.router.push(TaskCategoriesWebRoute(
        categoryId: 0,
        isComeFromDiscountedServices: true,
      ));
    } else {
      context.router.push(TaskCategoriesRoute(
        categoryId: 0,
        isComeFromDiscountedServices: true,
      ));
    }
  }
}

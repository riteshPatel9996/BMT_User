import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/request_a_service/request_a_service_form.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class TopNavBarWeb extends StatelessWidget {
  const TopNavBarWeb({super.key, this.aboutUs = false});
  final bool? aboutUs;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenWidth = MediaQuery.of(context).size.width;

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
          ? _buildMobileLayout(context)
          : _buildWebLayout(context, isTablet),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => _showMobileMenu(context),
        ),
        _buildContactIcons(),
      ],
    );
  }

  Widget _buildWebLayout(BuildContext context, bool isTablet) {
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
                      requestAService(context);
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
                    : _buildNavigationSection(isTablet, context),
              ),
            ),
            if (isTablet) const Spacer(),
            if (!isTablet) const Spacer(),
            if (!isTablet)
              showCompactContact ? _buildContactIcons() : _buildContactInfo()
            else
              _buildContactIcons(),
          ],
        );
      },
    );
  }

  Widget _buildNavigationSection(bool isTablet, BuildContext context) {
    final navigationItems = [
      // 'Enterprise',
      // 'Bulk Deals',
      'Request a Service',
      'BMT Goals',
    ];

    final navigationRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: navigationItems
          .map((text) => _buildTopNavLink(text, isTablet, context))
          .toList(),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: navigationRow,
    );
  }

  Widget _buildContactInfo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildContactItem(
          icon: Icons.phone_outlined,
          text: '1800 3000 5149',
        ),
        horizontalSpaceMedium,
        _buildContactItem(
          icon: Icons.chat_bubble_outline,
          text: 'Chat with us',
        ),
      ],
    );
  }

  Widget _buildContactIcons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildContactIconButton(Icons.phone_outlined),
        horizontalSpaceRegular,
        _buildContactIconButton(Icons.chat_bubble_outline),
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
            fontSize: 18,
            height: 1.2, // Line height = 120%
            letterSpacing: 0.0,
          ),
        ),
      ],
    );
  }

  Widget _buildContactIconButton(IconData icon) {
    return InkWell(
      child: Icon(
        icon,
        color: Colors.white,
      ),
      onTap: () {

        // Show contact options dialog/bottom sheet
      },
    );
  }

  Widget _buildTopNavLink(String text, bool isTablet, BuildContext context) {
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
            requestAService(context);
          } else if (text == 'BMT Goals') {
            context.router.push(AboutRoute(initialTabIndex: 2));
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

  void _showMobileMenu(BuildContext context) {
    final menuItems = [
      // 'Enterprise',
      // 'Bulk Deals',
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
                        requestAService(context);
                      } else if (item == 'BMT Goals') {
                        context.router.push(AboutRoute(initialTabIndex: 2));
                      }
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }
}

import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';

class TopNavBarWeb extends StatelessWidget {
  const TopNavBarWeb({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isMediumScreen = screenWidth < 1024;

    if (isSmallScreen) {
      return _buildMobileNavBar(context);
    }

    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * (isMediumScreen ? 0.05 : 0.1),
        vertical: 8,
      ),
      child: Row(
        children: [
          if (isMediumScreen)
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildTopNavLink('Enterprise'),
                    _buildTopNavLink('Bulk Deals'),
                    _buildTopNavLink('Request a Service'),
                    _buildTopNavLink('BMT Goals'),
                  ],
                ),
              ),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTopNavLink('Enterprise'),
                _buildTopNavLink('Bulk Deals'),
                _buildTopNavLink('Request a Service'),
                _buildTopNavLink('BMT Goals'),
              ],
            ),
          if (!isMediumScreen) const Spacer(),
          if (!isMediumScreen) _buildContactInfo() else _buildContactInfoIcon(),
        ],
      ),
    );
  }

  Widget _buildMobileNavBar(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              // Show drawer or bottom sheet with navigation links
              _showMobileMenu(context);
            },
          ),
          _buildContactInfoIcon(),
        ],
      ),
    );
  }

  Widget _buildContactInfo() {
    return Row(
      children: [
        Row(
          children: [
            const Icon(
              Icons.phone_outlined,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 4),
            Text(
              '1800 3000 5149',
              style: appTextTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        const SizedBox(width: 24),
        Row(
          children: [
            const Icon(
              Icons.chat_bubble_outline,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 4),
            Text(
              'Chat with us',
              style: appTextTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContactInfoIcon() {
    return IconButton(
      icon: const Icon(
        Icons.phone_outlined,
        color: Colors.white,
        size: 18,
      ),
      onPressed: () {
        // Show contact options dialog/bottom sheet
      },
    );
  }

  Widget _buildTopNavLink(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: TextButton(
        style: TextButton.styleFrom(
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () {},
        child: Text(
          text,
          style: appTextTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }

  void _showMobileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Enterprise'),
              onTap: () {
                Navigator.pop(context);
                // Handle navigation
              },
            ),
            ListTile(
              title: const Text('Bulk Deals'),
              onTap: () {
                Navigator.pop(context);
                // Handle navigation
              },
            ),
            ListTile(
              title: const Text('Request a Service'),
              onTap: () {
                Navigator.pop(context);
                // Handle navigation
              },
            ),
            ListTile(
              title: const Text('BMT Goals'),
              onTap: () {
                Navigator.pop(context);
                // Handle navigation
              },
            ),
          ],
        ),
      ),
    );
  }
}

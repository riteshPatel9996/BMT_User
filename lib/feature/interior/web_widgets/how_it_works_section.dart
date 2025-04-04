import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';

class HowItWorksSection extends StatelessWidget {
  final double maxWidth;

  const HowItWorksSection({super.key, required this.maxWidth});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final isTablet = screenWidth > 600 && screenWidth <= 900;
    
    // Calculate padding based on screen width
    double horizontalPadding;
    if (screenWidth > 1200) {
      horizontalPadding = screenWidth * 0.12;
    } else if (screenWidth > 900) {
      horizontalPadding = screenWidth * 0.08;
    } else if (screenWidth > 600) {
      horizontalPadding = screenWidth * 0.06;
    } else {
      horizontalPadding = screenWidth * 0.04;
    }

    return Container(
      width: maxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Text(
              'How it works?',
              style: isMobile 
                ? appTextTheme.titleMedium?.copyWith(
                    color: const Color(0xFF6A1B9A),
                    fontWeight: FontWeight.bold,
                  )
                : isTablet
                    ? appTextTheme.titleLarge?.copyWith(
                        color: const Color(0xFF6A1B9A),
                        fontWeight: FontWeight.bold,
                      )
                    : appTextTheme.headlineMedium?.copyWith(
                        color: const Color(0xFF6A1B9A),
                        fontWeight: FontWeight.bold,
                      ),
            ),
          ),
          verticalSpaceMedium,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStep(
                  context,
                  'Consultation',
                  'We kick things off with a friendly consultation to get to know your style, vision, and budget.',
                ),
                horizontalSpaceSmall,
                _buildStep(
                  context,
                  'A design made for You',
                  'Our designers craft a unique proposal, blending your feedback with our creative flair.',
                ),
                horizontalSpaceSmall,
                _buildStep(
                  context,
                  'We make it happen!',
                  'From start to finish, we handle everything—quality work, smooth timelines, zero hassle.',
                ),
                horizontalSpaceSmall,
                _buildStep(
                  context,
                  'The final flourish!',
                  'Our favourite part! Adding those perfect details for a space that feels just right.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(BuildContext context, String title, String description) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final isTablet = screenWidth > 600 && screenWidth <= 900;

    final stepWidth = isMobile ? 220.0 : isTablet ? 250.0 : 280.0;
    final imageHeight = isMobile ? 220.0 : isTablet ? 250.0 : 280.0;

    return SizedBox(
      width: stepWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: stepWidth,
            height: imageHeight,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: isMobile
                ? appTextTheme.titleSmall?.copyWith(
                    color: const Color(0xFF6A1B9A),
                    fontWeight: FontWeight.bold,
                  )
                : isTablet
                    ? appTextTheme.titleMedium?.copyWith(
                        color: const Color(0xFF6A1B9A),
                        fontWeight: FontWeight.bold,
                      )
                    : appTextTheme.titleLarge?.copyWith(
                        color: const Color(0xFF6A1B9A),
                        fontWeight: FontWeight.bold,
                      ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: isMobile
                ? appTextTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                    height: 1.5,
                  )
                : isTablet
                    ? appTextTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                        height: 1.5,
                      )
                    : appTextTheme.bodyLarge?.copyWith(
                        color: Colors.grey,
                        height: 1.5,
                      ),
          ),
        ],
      ),
    );
  }
}

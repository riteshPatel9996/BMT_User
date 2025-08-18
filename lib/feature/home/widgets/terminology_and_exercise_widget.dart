import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/featured_task_card.dart';
import 'package:bookmytask/feature/home/widgets/video_cards.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

// Define consistent card dimensions for different screen sizes
const double kCardHeightMobile = 222;
// const double kCardHeightDesktop = 460;
const double kCardWidthMobile = 245;

class TerminologyAndExerciseWidget extends StatefulWidget {
  const TerminologyAndExerciseWidget({
    super.key,
    required this.width,
    required this.testimonialChewieController,
    required this.expertiseChewieController,
    required this.isTestimonialMuted,
    required this.isExpertiseMuted,
  });
  final double width;
  final ChewieController testimonialChewieController;
  final ChewieController expertiseChewieController;
  final bool isTestimonialMuted;
  final bool isExpertiseMuted;
  @override
  State<TerminologyAndExerciseWidget> createState() =>
      _TerminologyAndExerciseWidgetState();
}

class _TerminologyAndExerciseWidgetState
    extends State<TerminologyAndExerciseWidget> {
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    // Following home_app_bar pattern - use isTablet to determine layout type
    final screenWidth = MediaQuery.of(context).size.width;

    return isTablet
        ? _buildMobileTabletLayout(isMobile, screenWidth)
        : _buildDesktopLayout(screenWidth);
  }

  Widget _buildMobileTabletLayout(bool isMobile, double screenWidth) {
    // Fixed height for all containers
    const cardHeight = kCardHeightMobile;
    // Fixed width for all containers
    const cardWidth = kCardWidthMobile;

    return Container(
      height: cardHeight + 20,
      margin: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 12,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            RunningVideoCardWithRating(
              screenWidth: screenWidth,
              cardWidth: cardWidth,
              cardHeight: cardHeight,
              chewieController: widget.testimonialChewieController,
              isMuted: widget.isTestimonialMuted,
              isMobile: true, // Always use mobile layout in tablet/mobile
            ),
            const SizedBox(width: 12),
            RunningVideoCard(
              screenWidth: screenWidth,
              cardWidth: cardWidth,
              cardHeight: cardHeight,
              chewieController: widget.expertiseChewieController,
              isMuted: widget.isExpertiseMuted,
              isMobile: true, // Always use mobile layout in tablet/mobile
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: cardWidth,
              height: cardHeight,
              child: FeaturedTaskCard(
                isMobile: true,
                screenWidth: screenWidth,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(double screenWidth) {
    final cardHeight = MediaQuery.of(context).size.height * .65;
    final cardWidth = MediaQuery.of(context).size.width * .26;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          RunningVideoCardWithRating(
            screenWidth: screenWidth,
            cardWidth: cardWidth,
            cardHeight: cardHeight,
            chewieController: widget.testimonialChewieController,
            isMuted: widget.isTestimonialMuted,
            isMobile: false,
          ),
          horizontalSpaceRegular,
          RunningVideoCard(
            screenWidth: screenWidth,
            cardWidth: cardWidth,
            cardHeight: cardHeight,
            chewieController: widget.expertiseChewieController,
            isMuted: widget.isExpertiseMuted,
            isMobile: false,
          ),
          horizontalSpaceRegular,
          SizedBox(
            width: cardWidth,
            height: cardHeight,
            child: FeaturedTaskCard(
              isMobile: false,
              screenWidth: screenWidth,
            ),
          ),
        ],
      ),
    );
  }
}

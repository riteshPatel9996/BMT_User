import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/featured_task_card.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class TerminologyAndExerciseWidget extends StatefulWidget {
  TerminologyAndExerciseWidget({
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
  bool isTestimonialMuted;
  bool isExpertiseMuted;
  @override
  State<TerminologyAndExerciseWidget> createState() =>
      _TerminologyAndExerciseWidgetState();
}

class _TerminologyAndExerciseWidgetState
    extends State<TerminologyAndExerciseWidget> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    return Container(
      height: isMobile ? 280 : 460,
      margin: EdgeInsets.symmetric(
        horizontal: isMobile ? 8 : MediaQuery.of(context).size.width * 0.1,
        vertical: 16,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            RunningVideoCardWithRating(
              screenWidth: screenWidth,
              chewieController: widget.testimonialChewieController,
              isMuted: widget.isTestimonialMuted,
              isMobile: isMobile,
            ),
            SizedBox(width: isMobile ? 12 : 16),
            // Second Video Card
            RunningVideoCard(
              screenWidth: screenWidth,
              chewieController: widget.expertiseChewieController,
              isMuted: widget.isExpertiseMuted,
              isMobile: isMobile,
            ),

            SizedBox(width: isMobile ? 12 : 16),
            // Featured Task Card
            FeaturedTaskCard(isMobile: isMobile, screenWidth: screenWidth),
            // Add extra padding at the end for mobile
            if (isMobile) const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class RunningVideoCard extends ConsumerStatefulWidget {
  RunningVideoCard({
    super.key,
    required this.screenWidth,
    required this.chewieController,
    required this.isMuted,
    required this.isMobile,
  });
  final double screenWidth;
  final ChewieController chewieController;
  bool isMuted;
  final bool isMobile;

  @override
  ConsumerState<RunningVideoCard> createState() => _RunningVideoCardState();
}

class _RunningVideoCardState extends ConsumerState<RunningVideoCard> {
  @override
  Widget build(BuildContext context) {
    final isMobileDevice = ref.read(checkDeviceProvider);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobileDevice ? 16 : 0,
      ),
      child: SizedBox(
        width: widget.isMobile
            ? widget.screenWidth * 0.5
            : widget.screenWidth * 0.25,
        height: isMobileDevice ? 205 : null,
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Chewie(
                  controller: widget.chewieController,
                ),
              ),
            ),
            Positioned(
                top: 8,
                right: 10,
                left: 10,
                child: RichText(
                  text: TextSpan(
                    text: 'Our experts complete',
                    style: appTextTheme.titleLarge?.copyWith(
                      color: AppColors.orangeColor,
                      fontSize: isMobileDevice ? 24 : null,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                          text: ' 200+ hours of training',
                          style: appTextTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontSize: isMobileDevice ? 24 : null,
                          )),
                      TextSpan(
                        text: ' to master every task for you',
                        style: appTextTheme.titleLarge?.copyWith(
                          color: AppColors.orangeColor,
                          fontSize: isMobileDevice ? 24 : null,
                        ),
                      ),
                    ],
                  ),
                )),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: Icon(
                  widget.isMuted ? Icons.volume_off : Icons.volume_up,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    widget.isMuted = !widget.isMuted;
                    widget.chewieController.setVolume(widget.isMuted ? 0 : 1);
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RunningVideoCardWithRating extends ConsumerStatefulWidget {
  RunningVideoCardWithRating({
    super.key,
    required this.screenWidth,
    required this.chewieController,
    required this.isMuted,
    required this.isMobile,
  });
  final double screenWidth;
  final ChewieController chewieController;
  bool isMuted;
  final bool isMobile;

  @override
  ConsumerState<RunningVideoCardWithRating> createState() =>
      _RunningVideoCardWithRatingState();
}

class _RunningVideoCardWithRatingState
    extends ConsumerState<RunningVideoCardWithRating> {
  @override
  Widget build(BuildContext context) {
    final isMobileDevice = ref.watch(checkDeviceProvider);
    return SizedBox(
      width: isMobileDevice
          ? widget.screenWidth * 0.5
          : widget.isMobile
              ? widget.screenWidth * 0.5
              : widget.screenWidth * 0.25,
      height: widget.isMobile ? 245 : null,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Chewie(
                controller: widget.chewieController,
              ),
            ),
          ),
          Positioned(
              top: 12,
              left: 12,
              child: Row(
                children: [
                  SvgPicture.asset(SvgPaths.starIcon,
                      height: isMobileDevice ? 14 : null),
                  const SizedBox(
                    width: 4,
                  ),
                  SvgPicture.asset(SvgPaths.starIcon,
                      height: isMobileDevice ? 14 : null),
                  const SizedBox(
                    width: 4,
                  ),
                  SvgPicture.asset(SvgPaths.starIcon,
                      height: isMobileDevice ? 14 : null),
                  const SizedBox(
                    width: 4,
                  ),
                  SvgPicture.asset(SvgPaths.starIcon,
                      height: isMobileDevice ? 14 : null),
                  const SizedBox(
                    width: 4,
                  ),
                  SvgPicture.asset(SvgPaths.starIcon,
                      height: isMobileDevice ? 14 : null),
                ],
              )),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              icon: Icon(
                widget.isMuted ? Icons.volume_off : Icons.volume_up,
                color: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  widget.isMuted = !widget.isMuted;
                  widget.chewieController.setVolume(widget.isMuted ? 0 : 1);
                });
              },
            ),
          ),
          Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: Container(
                padding: EdgeInsets.only(
                    top: isMobileDevice ? 10 : 21,
                    bottom: isMobileDevice ? 10 : 21,
                    left: 10),
                decoration: const BoxDecoration(color: Color(0XFFEBEBEB)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Mr Yash Malhotra",
                      style: appTextTheme.displayMedium?.copyWith(
                          color: AppColors.primary,
                          fontSize: isMobileDevice ? 18 : null),
                    ),
                    verticalSpaceSmall,
                    Text(
                      "Booked chef at home",
                      style: isMobileDevice
                          ? appTextTheme.headlineSmall?.copyWith(
                              color: AppColors.greyColor2,
                            )
                          : appTextTheme.titleSmall?.copyWith(
                              color: AppColors.blackColor2,
                            ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

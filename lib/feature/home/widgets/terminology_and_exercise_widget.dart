import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/featured_task_card.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
            SizedBox(
              width: isMobile ? screenWidth * 0.5 : screenWidth * 0.25,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Chewie(
                        controller: widget.testimonialChewieController,
                      ),
                    ),
                  ),
                  Positioned(
                      top: 12,
                      left: 12,
                      child: Row(
                        children: [
                          SvgPicture.asset(SvgPaths.starIcon),
                          const SizedBox(
                            width: 4,
                          ),
                          SvgPicture.asset(SvgPaths.starIcon),
                          const SizedBox(
                            width: 4,
                          ),
                          SvgPicture.asset(SvgPaths.starIcon),
                          const SizedBox(
                            width: 4,
                          ),
                          SvgPicture.asset(SvgPaths.starIcon),
                          const SizedBox(
                            width: 4,
                          ),
                          SvgPicture.asset(SvgPaths.starIcon),
                        ],
                      )),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      icon: Icon(
                        widget.isTestimonialMuted
                            ? Icons.volume_off
                            : Icons.volume_up,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          widget.isTestimonialMuted =
                              !widget.isTestimonialMuted;
                          widget.testimonialChewieController
                              .setVolume(widget.isTestimonialMuted ? 0 : 1);
                        });
                      },
                    ),
                  ),
                  Positioned(
                      bottom: 0,
                      right: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.only(
                            top: 21, bottom: 21, left: 10),
                        decoration:
                            const BoxDecoration(color: Color(0XFFEBEBEB)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Mr Yash Malhotra",
                              style: appTextTheme.displayMedium
                                  ?.copyWith(color: AppColors.primary),
                            ),
                            verticalSpaceSmall,
                            Text(
                              "Booked chef at home",
                              style: appTextTheme.titleSmall
                                  ?.copyWith(color: AppColors.blackColor2),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
            SizedBox(width: isMobile ? 12 : 16),
            // Second Video Card
            SizedBox(
              width: isMobile ? screenWidth * 0.5 : screenWidth * 0.25,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child:
                          Chewie(controller: widget.expertiseChewieController),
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
                          ),
                          children: <TextSpan>[
                            TextSpan(
                                text: ' 200+ hours of training',
                                style: appTextTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                )),
                            TextSpan(
                              text: ' to master every task for you',
                              style: appTextTheme.titleLarge?.copyWith(
                                color: AppColors.orangeColor,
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
                        widget.isExpertiseMuted
                            ? Icons.volume_off
                            : Icons.volume_up,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          widget.isExpertiseMuted = !widget.isExpertiseMuted;
                          widget.expertiseChewieController
                              .setVolume(widget.isExpertiseMuted ? 0 : 1);
                        });
                      },
                    ),
                  ),
                ],
              ),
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


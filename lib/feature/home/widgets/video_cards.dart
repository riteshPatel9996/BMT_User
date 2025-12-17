import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RunningVideoCard extends ConsumerStatefulWidget {
  const RunningVideoCard({
    super.key,
    required this.screenWidth,
    this.cardWidth,
    this.cardHeight,
    required this.chewieController,
    required this.isMuted,
    this.isMobile = false,
  });
  final double screenWidth;
  final double? cardWidth;
  final double? cardHeight;
  final ChewieController chewieController;
  final bool isMuted;
  final bool isMobile;

  @override
  ConsumerState<RunningVideoCard> createState() => _RunningVideoCardState();
}

class _RunningVideoCardState extends ConsumerState<RunningVideoCard> {
  @override
  Widget build(BuildContext context) {
    final width = widget.cardWidth ??
        (widget.isMobile
            ? 245
            : MediaQuery.of(context).size.width * .26);
    final height = widget.cardHeight ??
        (widget.isMobile
            ? 222
            : MediaQuery.of(context).size.height * .7);

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xff61007D), Color(0xffB000E3)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
                stops: [0.0, 1.0],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: width,
                height: height,
                child: OverflowBox(
                  maxWidth: width * 2,
                  maxHeight: height * 2,
                  child: Transform.scale(
                    scale: 2.0,
                    child: Chewie(
                      controller: widget.chewieController,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: widget.isMobile ? 8 : 16,
            right: 10,
            left: 10,
            child: RichText(
              text: TextSpan(
                text: 'Our experts complete',
                style: appTextTheme.titleLarge?.copyWith(
                  color: AppColors.orangeColor,
                  fontSize: widget.isMobile ? 24 : 32,
                  fontWeight: FontWeight.w500,
                ),
                children: <TextSpan>[
                  TextSpan(
                    text: widget.isMobile ? ' 200+ hours' : '\n200+ hours',
                    style: appTextTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: widget.isMobile ? 24 : 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: widget.isMobile ? ' of training' : ' of training',
                    style: appTextTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: widget.isMobile ? 24 : 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: widget.isMobile
                        ? ' to master every task'
                        : '\nto master every task',
                    style: appTextTheme.titleLarge?.copyWith(
                      color: AppColors.orangeColor,
                      fontSize: widget.isMobile ? 24 : 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: ' for you',
                    style: appTextTheme.titleLarge?.copyWith(
                      color: AppColors.orangeColor,
                      fontSize: widget.isMobile ? 24 : 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RunningVideoCardWithRating extends ConsumerStatefulWidget {
  const RunningVideoCardWithRating({
    super.key,
    required this.screenWidth,
    this.cardWidth,
    this.cardHeight,
    required this.chewieController,
    required this.isMuted,
    this.isMobile = false,
  });
  final double screenWidth;
  final double? cardWidth;
  final double? cardHeight;
  final ChewieController chewieController;
  final bool isMuted;
  final bool isMobile;

  @override
  ConsumerState<RunningVideoCardWithRating> createState() =>
      _RunningVideoCardWithRatingState();
}

class _RunningVideoCardWithRatingState
    extends ConsumerState<RunningVideoCardWithRating> {
  @override
  Widget build(BuildContext context) {
    final width = widget.cardWidth ??
        (widget.isMobile
            ? 245
            : MediaQuery.of(context).size.width * .26);
    final height = widget.cardHeight ??
        (widget.isMobile
            ? 222
            : MediaQuery.of(context).size.height * .6);

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff61007D), Color(0xffB000E3)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 1.0],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: width,
                height: height,
                child: OverflowBox(
                  maxWidth: width * 2,
                  maxHeight: height * 2,
                  child: Transform.scale(
                    scale: 2.0,
                    child: Chewie(
                      controller: widget.chewieController,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Row(
              children: List.generate(
                5,
                (index) => Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: SvgPicture.asset(
                    SvgPaths.starIcon,
                    height: widget.isMobile ? 14 : 18,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: widget.isMobile ? 12 : 16,
                horizontal: 10,
              ),
              decoration: const BoxDecoration(
                color: Color(0XFFEBEBEB),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Mr Yash Malhotra",
                    style: appTextTheme.displayMedium?.copyWith(
                      color: AppColors.primary,
                      fontSize: widget.isMobile ? 16 : 24,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Booked chef at home",
                    style: widget.isMobile
                        ? appTextTheme.headlineSmall?.copyWith(
                            color: Color(0xff6A6A6A), fontSize: kIsWeb ? 12 : 12.sp,
                          )
                        : appTextTheme.titleSmall?.copyWith(
                            color: const Color(0xff6A6A6A),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
} 
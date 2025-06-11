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
import 'package:responsive_framework/responsive_framework.dart';
import 'package:video_player/video_player.dart';

// Define consistent card dimensions for different screen sizes
const double kCardHeightMobile = 240;
// const double kCardHeightDesktop = 460;
// Use fixed widths instead of percentages for consistent sizing
const double kCardWidthMobile = 260;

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
    final cardHeight = kCardHeightMobile;
    // Fixed width for all containers
    final cardWidth = kCardWidthMobile;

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

class RunningVideoCard extends ConsumerStatefulWidget {
  RunningVideoCard({
    super.key,
    required this.screenWidth,
    this.cardWidth,
    this.cardHeight,
    required this.chewieController,
    required this.isMuted,
    this.isMobile = false,
  });
  final double screenWidth;
  double? cardWidth;
  double? cardHeight;
  final ChewieController chewieController;
  bool isMuted;
  final bool isMobile;

  @override
  ConsumerState<RunningVideoCard> createState() => _RunningVideoCardState();
}

class _RunningVideoCardState extends ConsumerState<RunningVideoCard> {
  @override
  Widget build(BuildContext context) {
    final width = widget.cardWidth ??
        (widget.isMobile
            ? kCardWidthMobile
            : MediaQuery.of(context).size.width * .26);
    final height = widget.cardHeight ??
        (widget.isMobile
            ? kCardHeightMobile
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
              child: widget.isMobile
                  ? Container(
                      width: width,
                      height: height,
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: SizedBox(
                          width: 16,
                          height: 9,
                          child: Chewie(
                            controller: widget.chewieController,
                          ),
                        ),
                      ),
                    )
                  : Chewie(
                      controller: widget.chewieController,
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
                  fontSize: widget.isMobile ? 20 : 32,
                  fontWeight: FontWeight.w500,
                ),
                children: <TextSpan>[
                  TextSpan(
                    text: widget.isMobile ? ' 200+ hours' : '\n200+ hours',
                    style: appTextTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: widget.isMobile ? 20 : 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: widget.isMobile ? ' of training' : ' of training',
                    style: appTextTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: widget.isMobile ? 20 : 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: widget.isMobile
                        ? ' to master every task'
                        : '\nto master every task',
                    style: appTextTheme.titleLarge?.copyWith(
                      color: AppColors.orangeColor,
                      fontSize: widget.isMobile ? 20 : 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: ' for you',
                    style: appTextTheme.titleLarge?.copyWith(
                      color: AppColors.orangeColor,
                      fontSize: widget.isMobile ? 20 : 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                padding: EdgeInsets.all(widget.isMobile ? 8 : 12),
                constraints: const BoxConstraints(),
                icon: Icon(
                  widget.isMuted ? Icons.volume_off : Icons.volume_up,
                  color: Colors.white,
                  size: widget.isMobile ? 16 : 20,
                ),
                onPressed: () {
                  setState(() {
                    widget.isMuted = !widget.isMuted;
                    widget.chewieController.setVolume(widget.isMuted ? 0 : 1);
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RunningVideoCardWithRating extends ConsumerStatefulWidget {
  RunningVideoCardWithRating({
    super.key,
    required this.screenWidth,
    this.cardWidth,
    this.cardHeight,
    required this.chewieController,
    required this.isMuted,
    this.isMobile = false,
  });
  final double screenWidth;
  double? cardWidth;
  double? cardHeight;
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
    final width = widget.cardWidth ??
        (widget.isMobile
            ? kCardWidthMobile
            : MediaQuery.of(context).size.width * .26);
    final height = widget.cardHeight ??
        (widget.isMobile
            ? kCardHeightMobile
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
              ),              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: widget.isMobile
                  ? Container(
                      width: width,
                      height: height,
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: SizedBox(
                          width: 16,
                          height: 9,
                          child: Chewie(
                            controller: widget.chewieController,
                          ),
                        ),
                      ),
                    )
                  : Chewie(
                      controller: widget.chewieController,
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
            top: 8,
            right: 8,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                padding: EdgeInsets.all(widget.isMobile ? 8 : 12),
                constraints: const BoxConstraints(),
                icon: Icon(
                  widget.isMuted ? Icons.volume_off : Icons.volume_up,
                  color: Colors.white,
                  size: widget.isMobile ? 16 : 20,
                ),
                onPressed: () {
                  setState(() {
                    widget.isMuted = !widget.isMuted;
                    widget.chewieController.setVolume(widget.isMuted ? 0 : 1);
                  });
                },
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
                            color: AppColors.greyColor2,
                            fontSize: 12,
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

// New self-contained video widget
class SelfContainedVideoCard extends StatefulWidget {
  const SelfContainedVideoCard({
    super.key,
    required this.videoUrl,
    required this.isMobile,
    this.cardWidth,
    this.cardHeight,
    this.showRating = false,
  });

  final String videoUrl;
  final bool isMobile;
  final double? cardWidth;
  final double? cardHeight;
  final bool showRating;

  @override
  State<SelfContainedVideoCard> createState() => _SelfContainedVideoCardState();
}

class _SelfContainedVideoCardState extends State<SelfContainedVideoCard> {
  late VideoPlayerController _videoController;
  late ChewieController _chewieController;
  bool _isInitialized = false;
  bool _isMuted = true;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    _videoController = VideoPlayerController.network(widget.videoUrl);
    await _videoController.initialize();
    
    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: true,
      looping: true,
      showControls: false,
    );

    _videoController.setLooping(true);
    _videoController.setVolume(0);
    _videoController.play();

    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    _chewieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.cardWidth ??
        (widget.isMobile ? kCardWidthMobile : MediaQuery.of(context).size.width * .26);
    final height = widget.cardHeight ??
        (widget.isMobile ? kCardHeightMobile : MediaQuery.of(context).size.height * .7);

    if (!_isInitialized) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xff61007D), Color(0xffB000E3)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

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
              child: widget.isMobile
                  ? Container(
                      width: width,
                      height: height,
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: SizedBox(
                          width: 16,
                          height: 9,
                          child: Chewie(controller: _chewieController),
                        ),
                      ),
                    )
                  : Chewie(controller: _chewieController),
            ),
          ),
          // Rating stars (if enabled)
          if (widget.showRating)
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
          // Volume control
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                padding: EdgeInsets.all(widget.isMobile ? 8 : 12),
                constraints: const BoxConstraints(),
                icon: Icon(
                  _isMuted ? Icons.volume_off : Icons.volume_up,
                  color: Colors.white,
                  size: widget.isMobile ? 16 : 20,
                ),
                onPressed: () {
                  setState(() {
                    _isMuted = !_isMuted;
                    _chewieController.setVolume(_isMuted ? 0 : 1);
                  });
                },
              ),
            ),
          ),
          // Text overlay for main video
          if (!widget.showRating)
            Positioned(
              top: widget.isMobile ? 8 : 16,
              right: 10,
              left: 10,
              child: RichText(
                text: TextSpan(
                  text: 'Our experts complete',
                  style: appTextTheme.titleLarge?.copyWith(
                    color: AppColors.orangeColor,
                    fontSize: widget.isMobile ? 20 : 32,
                    fontWeight: FontWeight.w500,
                  ),
                  children: <TextSpan>[
                    TextSpan(
                      text: widget.isMobile ? ' 200+ hours' : '\n200+ hours',
                      style: appTextTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontSize: widget.isMobile ? 20 : 32,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: widget.isMobile ? ' of training' : ' of training',
                      style: appTextTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontSize: widget.isMobile ? 20 : 32,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: widget.isMobile ? ' to master every task' : '\nto master every task',
                      style: appTextTheme.titleLarge?.copyWith(
                        color: AppColors.orangeColor,
                        fontSize: widget.isMobile ? 20 : 32,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: ' for you',
                      style: appTextTheme.titleLarge?.copyWith(
                        color: AppColors.orangeColor,
                        fontSize: widget.isMobile ? 20 : 32,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // Bottom info for rating videos
          if (widget.showRating)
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
                              color: AppColors.greyColor2,
                              fontSize: 12,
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

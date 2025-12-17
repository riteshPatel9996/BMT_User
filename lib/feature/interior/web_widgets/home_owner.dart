import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProudHomeOwners extends StatefulWidget {
  const ProudHomeOwners({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  State<ProudHomeOwners> createState() => _ProudHomeOwnersState();
}

class _ProudHomeOwnersState extends State<ProudHomeOwners> {
  final List<VideoPlayerController> _videoControllers = [];
  final List<ChewieController> _chewieControllers = [];
  final List<bool> _isMuted = [];

  @override
  void initState() {
    super.initState();
    _initializeVideoPlayers();
  }

  @override
  void dispose() {
    for (var controller in _videoControllers) {
      controller.dispose();
    }
    for (var controller in _chewieControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _initializeVideoPlayers() async {
    final List<String> videoUrls = [
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    ];

    for (var url in videoUrls) {
      final videoController = VideoPlayerController.network(url);
      await videoController.initialize();
      videoController.play();
      videoController.setLooping(true);
      videoController.setVolume(0);

      final chewieController = ChewieController(
        videoPlayerController: videoController,
        autoPlay: true,
        looping: true,
        showControls: false,
      );

      setState(() {
        _videoControllers.add(videoController);
        _chewieControllers.add(chewieController);
        _isMuted.add(true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final isTablet = screenWidth > 600 && screenWidth <= 900;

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

    return SizedBox(
      width: widget.maxWidth,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: widget.maxWidth,
            color: const Color(0xffF2F2F2),
            padding: EdgeInsets.only(bottom: isMobile ? 250 : 150),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                verticalSpaceMedium,
                Text(
                  'Hear it from our proud home owners',
                  style: isMobile
                      ? appTextTheme.titleLarge?.copyWith(fontSize: kIsWeb ? 20 : 20.sp)
                      : isTablet
                          ? appTextTheme.titleLarge?.copyWith(fontSize: kIsWeb ? 25 : 25.sp)
                          : appTextTheme.titleLarge?.copyWith(),
                ),
                verticalSpaceMedium,
                if (_chewieControllers.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else
                  SizedBox(
                    height: isMobile ? 280 : 400,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                      scrollDirection: Axis.horizontal,
                      itemCount: _chewieControllers.length,
                      separatorBuilder: (context, index) => horizontalSpaceRegular,
                      itemBuilder: (context, index) {
                        return SizedBox(
                          width: isMobile
                              ? screenWidth * 0.8
                              : isTablet
                                  ? screenWidth * 0.45
                                  : screenWidth * 0.3,
                          child: Column(
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Chewie(
                                              controller: _chewieControllers[index],
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  if (_videoControllers[index]
                                                      .value
                                                      .isPlaying) {
                                                    _videoControllers[index]
                                                        .pause();
                                                  } else {
                                                    _videoControllers[index]
                                                        .play();
                                                  }
                                                });
                                              },
                                              child:  Icon(
                                                  _videoControllers[index]
                                                          .value
                                                          .isPlaying
                                                      ? Icons.pause_circle_outline_outlined
                                                      : Icons.play_circle_outline_rounded,
                                                  color: Colors.white,
                                                  size: 60,
                                                ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 12,
                                      left: 12,
                                      child: Row(
                                        children: List.generate(
                                          5,
                                          (starIndex) => Padding(
                                            padding:
                                                const EdgeInsets.only(right: 4),
                                            child: SvgPicture.asset(
                                              SvgPaths.starIcon,
                                              height: isMobile ? 14 : 20,
                                              color: const Color(0xFFFF9800),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: IconButton(
                                        icon: Icon(
                                          _isMuted[index]
                                              ? Icons.volume_off
                                              : Icons.volume_up,
                                          color: Colors.white,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _isMuted[index] = !_isMuted[index];
                                            _videoControllers[index].setVolume(
                                                _isMuted[index] ? 0 : 1);
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: isMobile ? 12 : 16,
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
                                  children: [
                                    Text(
                                      "Mr Yash Malhotra",
                                      style: (isMobile
                                              ? appTextTheme.titleSmall
                                              : appTextTheme.titleMedium)
                                          ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    verticalSpaceSmall,
                                    Text(
                                      "2,300 sq ft home in Malad",
                                      style: (isMobile
                                              ? appTextTheme.bodySmall
                                              : appTextTheme.bodyMedium)
                                          ?.copyWith(
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                verticalSpaceLarge200
              ],
            ),
          ),
          Positioned(
            bottom: -250,
            left: 0,
            right: 0,
            child: HomeOwner(maxWidth: widget.maxWidth),
          ),
        ],
      ),
    );
  }
}

class HomeOwner extends StatefulWidget {
  const HomeOwner({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  State<HomeOwner> createState() => _HomeOwnerState();
}

class _HomeOwnerState extends State<HomeOwner> {
  Widget _buildFeatureRow(String text, {bool showDivider = true}) {
    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(
              SvgPaths.logo,
              color: const Color(0xFFFF9800),
              height: 20,
              width: 20,
            ),
            horizontalSpaceSmall,
            Expanded(
              child: Text(
                text,
                style: appTextTheme.bodySmall?.copyWith(
                  color: Colors.white,
                ),
              ),
            )
          ],
        ),
        if (showDivider) ...[
          verticalSpaceTiny,
          const Divider(color: Colors.white),
          verticalSpaceTiny,
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final isTablet = screenWidth > 600 && screenWidth <= 900;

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

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Container(
        width: widget.maxWidth,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Color(0XFF61007D), Color(0xffB000E3)],
          ),
        ),
        child: isMobile
            ? _buildMobileLayout()
            : isTablet
                ? _buildTabletLayout()
                : _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
          child: Image.asset(
            AppPaths.tableImg,
            height: 200,
            fit: BoxFit.cover,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: _buildContent(isMobile: true),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
          child: Image.asset(
            AppPaths.tableImg,
            height: 300,
            fit: BoxFit.cover,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(32),
          child: _buildContent(isTablet: true),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 1,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: Image.asset(
                AppPaths.tableImg,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent({bool isMobile = false, bool isTablet = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFFF9800),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            "Additional Certified Tasks",
            style:
                (isMobile ? appTextTheme.labelSmall : appTextTheme.labelMedium)
                    ?.copyWith(
              color: Colors.white,
            ),
          ),
        ),
        verticalSpaceMedium,
        Text(
          "Expert Vastu Consultation",
          style: (isMobile ? appTextTheme.titleMedium : appTextTheme.titleLarge)
              ?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        verticalSpaceRegular,
        Text("Starting at just ₹1000 ",
            style: isMobile
                ? appTextTheme.bodySmall?.copyWith(color: Colors.white)
                : appTextTheme.labelMedium?.copyWith(color: Colors.white)),
        verticalSpaceMedium,
        Text(
          "Sollicitudin lacus, ut interdum tellus elit sed risus eget Lorem ipsum dolor sit Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus.",
          style: appTextTheme.headlineSmall?.copyWith(color: Colors.white),
          maxLines: isMobile ? 3 : 4,
          overflow: TextOverflow.ellipsis,
        ),
        verticalSpaceMedium,
        _buildFeatureRow("Verified designers from our inhouse..."),
        _buildFeatureRow("Verified designers from our inhouse..."),
        _buildFeatureRow("Verified designers from our inhouse..."),
        _buildFeatureRow("Verified designers from our inhouse...",
            showDivider: false),
      ],
    );
  }
}


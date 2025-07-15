import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/screens/bottom_nav_bar.dart';
import 'package:bookmytask/feature/home/widgets/app_promotion.dart';
import 'package:bookmytask/feature/home/widgets/demand_task_widget.dart';
import 'package:bookmytask/feature/home/widgets/discount_sercvices_widget.dart';
import 'package:bookmytask/feature/home/widgets/enterise_tasks.dart';
import 'package:bookmytask/feature/home/widgets/enterprise_solution_card.dart';
import 'package:bookmytask/feature/home/widgets/featured_task_card.dart';
import 'package:bookmytask/feature/home/widgets/home_app_bar.dart';
import 'package:bookmytask/feature/home/widgets/membership_card.dart';
import 'package:bookmytask/feature/home/widgets/scrolling_services.dart';
import 'package:bookmytask/feature/home/widgets/search_bar_home_web.dart';
import 'package:bookmytask/feature/home/widgets/terminology_and_exercise_widget.dart';
import 'package:bookmytask/feature/home/widgets/today_disocunted_services.dart';
import 'package:bookmytask/feature/home/widgets/top_nav_bar_web.dart';
import 'package:bookmytask/feature/home/widgets/web_footer_section.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:video_player/video_player.dart';
import 'package:bookmytask/feature/home/widgets/service_category_bar.dart';
import 'package:bookmytask/feature/home/widgets/interior_design_services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../core/constants/paths.dart';
import '../../../core/router/app_router.gr.dart';


const double kTabletBreakpoint = 768.0;
const double kDesktopBreakpoint = 1024.0;

@RoutePage()
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final GlobalKey _pageWrapperKey = GlobalKey();
  late VideoPlayerController _testimonialVideoController;
  late VideoPlayerController _expertiseVideoController;
  late ChewieController _testimonialChewieController;
  late ChewieController _expertiseChewieController;
  bool isTestimonialMuted = true;
  bool isExpertiseMuted = true;
  bool _videosInitialized = false;
  int _currentIndex = 0;
  @override
  void initState() {
    super.initState();
    _initializeVideoPlayers();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final element = _pageWrapperKey.currentContext?.findRenderObject();
      if (element != null) {
        try {
          final htmlElement = (element as dynamic).htmlElement;
          htmlElement?.classes?.add('prevent-history-swipe');
        } catch (e) {
          debugPrint("Unable to add prevent-history-swipe: $e");
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return kIsWeb
        ? Scaffold(
            backgroundColor: Colors.white,
            body: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  children: [
                    const TopNavBarWeb(),
                    verticalSpaceSemiLarge,
                    const HomeAppBar(),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            verticalSpaceMediumLarge,
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 20  :isTablet? 40: 267,
                              ),
                              child: const SearchBarHome(),
                            ),
                            verticalSpaceMediumLarge,
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: isMobile ? 8.0 : 121),
                              child: const DiscountServicesWidget(),
                            ),
                            const SizedBox(
                              height: 69,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: isMobile
                                      ? 20
                                      : isTablet
                                          ? 24
                                          : 122),
                              child: _videosInitialized
                                  ? TerminologyAndExerciseWidget(
                                      width: constraints.maxWidth,
                                      testimonialChewieController:
                                          _testimonialChewieController,
                                      expertiseChewieController:
                                          _expertiseChewieController,
                                      isTestimonialMuted: isTestimonialMuted,
                                      isExpertiseMuted: isExpertiseMuted,
                                    )
                                  : Container(
                                      height: 240,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                            ),
                            verticalSpaceLarge120,
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: _buildMiddleText(isMobile,
                                  isTablet: isTablet),
                            ),
                            verticalSpaceLarge120,
                            const TodayDiscountedServices(),
                            verticalSpaceLarge120,
                            const MembershipCard(),
                            verticalSpaceLarge120,
                            ScrollingServices(width: constraints.maxWidth),
                            verticalSpaceLargest,
                            InteriorDesignServices(width: constraints.maxWidth),
                            verticalSpaceLarge100,
                            const ServiceCategoryBar(),
                            verticalSpaceMediumLarge,
                            Container(
                              color: const Color(0XFFF2F2F2),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: isMobile
                                        ? 16
                                        : isTablet
                                            ? 24
                                            : 120,
                                    vertical: isMobile
                                        ? 24
                                        : isTablet
                                            ? 30
                                            : 60),
                                child: Column(
                                  children: [
                                    const EnterpriseSolutionCard(),
                                    verticalSpaceLargest,
                                    const EnterpriseTasks(),
                                  ],
                                ),
                              ),
                            ),
                            verticalSpaceLarge100,
                            const AppPromotion(),
                            verticalSpaceLarge100,
                            const WebFooterSection(),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          )
        : Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  verticalSpaceTop,
                  _homeAppBar(),
                  verticalSpaceMedium,
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 16 : 267,
                            ),
                            child: const SearchBarHome(),
                          ),
                          verticalSpaceSemiLarge,
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 0 : 121),
                            child: const DiscountServicesWidget(),
                          ),
                          verticalSpaceLarge,
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: _videosInitialized
                                ? RunningVideoCard(
                                    screenWidth:
                                        MediaQuery.of(context).size.width,
                                    chewieController:
                                        _expertiseChewieController,
                                    isMuted: isExpertiseMuted,
                                    isMobile: isMobile)
                                : Container(
                                    width: double.infinity,
                                    height: 240,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xff61007D),
                                          Color(0xffB000E3)
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                          ),
                          verticalSpaceLarge,
                          FeaturedTaskCard(
                              screenWidth: MediaQuery.of(context).size.width,
                              isMobile: isMobile),
                          verticalSpaceLarge,
                          SizedBox(
                            height: 309,
                            child: _videosInitialized
                                ? ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemBuilder: (context, index) {
                                      return Padding(
                                        padding: EdgeInsets.only(
                                            left: index == 0 ? 16 : 0,
                                            right: index == 9 ? 16 : 0),
                                        child: RunningVideoCardWithRating(
                                          screenWidth:
                                              MediaQuery.of(context).size.width,
                                          chewieController:
                                              _testimonialChewieController,
                                          isMuted: isTestimonialMuted,
                                          isMobile: isMobile,
                                        ),
                                      );
                                    },
                                    itemCount: 10,
                                    separatorBuilder:
                                        (BuildContext context, int index) {
                                      return horizontalSpaceSmall;
                                    },
                                  )
                                : const Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.grey,
                                    ),
                                  ),
                          ),
                          verticalSpaceLarge,
                          const TodayDiscountedServices(),
                          verticalSpaceLarge,
                          _buildMiddleText(isMobile),
                          verticalSpaceLarge,
                          ScrollingServices(
                              width: MediaQuery.of(context).size.width),
                          verticalSpaceLarge,
                          InteriorDesignServices(
                              width: MediaQuery.of(context).size.width),
                          verticalSpaceMedium,
                          const ServiceCategoryBar(),
                          verticalSpaceMedium,
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            color: const Color(0xffF2F2F2),
                            child: Column(
                              children: [
                                const EnterpriseSolutionCard(),
                                verticalSpaceMedium,
                                const TodayDiscountedServices(),
                              ],
                            ),
                          ),
                          verticalSpaceMedium,
                          const DemandTaskWidget(),
                          verticalSpaceMedium
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
  }

  Column _buildMiddleText(bool isMobileDevice, {bool isTablet = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          "Experience the change with our ",
          textAlign: TextAlign.center,
          style: appTextTheme.titleLarge?.copyWith(
              foreground: Paint()
                ..shader = isTablet
                    ? linearGradientTextColor
                    : linearGradientTextColorWeb,
              fontSize: isMobileDevice
                  ? 24
                  : isTablet
                      ? 35
                      : 48),
        ),
        Text(
          "trained professionals verified by securitas",
          textAlign: TextAlign.center,
          style: appTextTheme.titleLarge?.copyWith(
              fontSize: isMobileDevice
                  ? 24
                  : isTablet
                      ? 35
                      : 48,
              color: AppColors.orangeColor),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _testimonialVideoController.dispose();
    _expertiseVideoController.dispose();
    _testimonialChewieController.dispose();
    _expertiseChewieController.dispose();
    super.dispose();
  }

  void _initializeVideoPlayers() async {
    _testimonialVideoController = VideoPlayerController.network(
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    );

    _expertiseVideoController = VideoPlayerController.network(
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    );

    // Initialize both controllers
    await Future.wait([
      _testimonialVideoController.initialize(),
      _expertiseVideoController.initialize(),
    ]);

    // Create Chewie controllers first
    _testimonialChewieController = ChewieController(
      videoPlayerController: _testimonialVideoController,
      autoPlay: true,
      looping: true,
      showControls: false,
    );

    _expertiseChewieController = ChewieController(
      videoPlayerController: _expertiseVideoController,
      autoPlay: true,
      looping: true,
      showControls: false,
    );

    // Configure video controllers after Chewie controllers are created
    _testimonialVideoController.setLooping(true);
    _testimonialVideoController.setVolume(0);
    _testimonialVideoController.play();

    _expertiseVideoController.setLooping(true);
    _expertiseVideoController.setVolume(0);
    _expertiseVideoController.play();

    // Trigger rebuild now that everything is ready
    if (mounted) {
      setState(() {
        _videosInitialized = true;
      });
    }
  }

  Widget _homeAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      child: Row(
        children: [
          Row(
            children: [
              Text(
                'Home',
                style: appTextTheme.titleSmall?.copyWith(
                  fontSize: 16,
                  color: AppColors.secondary,
                ),
              ),
              horizontalSpaceSmall,
              SvgPicture.asset(
                SvgPaths.arrowDownIcon,
                height: 8,
                width: 8,
                color: AppColors.secondary,
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              SvgPicture.asset(
                SvgPaths.checklists,
                height: 24,
                width: 24,
                color: AppColors.secondary,
              ),
              horizontalSpaceMedium,
              InkWell(
                onTap: () {
                  context.router.push(BottomNavBarRoute(currentIndex: 2));
                },
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

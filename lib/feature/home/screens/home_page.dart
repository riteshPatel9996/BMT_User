import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/screens/sub_view/home_content.dart';
import 'package:bookmytask/feature/home/screens/sub_view/home_content_web.dart';
import 'package:bookmytask/feature/home/widgets/app_promotion.dart';
import 'package:bookmytask/feature/home/widgets/demand_task_widget.dart';
import 'package:bookmytask/feature/home/widgets/discount_sercvices_widget.dart';
import 'package:bookmytask/feature/home/widgets/enterise_tasks.dart';
import 'package:bookmytask/feature/home/widgets/enterprise_solution_card.dart';
import 'package:bookmytask/feature/home/widgets/home_app_bar.dart';
import 'package:bookmytask/feature/home/widgets/membership_card.dart';
import 'package:bookmytask/feature/home/widgets/scrolling_services.dart';
import 'package:bookmytask/feature/home/widgets/search_bar_home.dart';
import 'package:bookmytask/feature/home/widgets/today_disocunted_services.dart';
import 'package:bookmytask/feature/home/widgets/top_nav_bar_web.dart';
import 'package:bookmytask/feature/home/widgets/web_footer_section.dart';
import 'package:bookmytask/feature/home/widgets/animated_text_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:bookmytask/feature/home/widgets/service_category_bar.dart';
import 'package:bookmytask/feature/home/widgets/interior_design_services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../core/constants/paths.dart';
import '../../../core/router/app_router.gr.dart';
import '../../task/widgets/cart_icon_with_count.dart';
import '../providers/home_data_provider.dart';

@RoutePage()
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final GlobalKey _pageWrapperKey = GlobalKey();

  @override
  void initState() {
    super.initState();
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
    final homeDataAsync = ref.watch(homeDataProvider);
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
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
                                horizontal: isMobile
                                    ? 20
                                    : isTablet
                                        ? 40
                                        : 267,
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
                            homeDataAsync.when(
                              data: (homeData) {
                                if (homeData == null) {
                                  return const Center(
                                      child: Text('Failed to load home data'));
                                }
                                return isDesktop
                                    ? HomeContentWeb(homeData: homeData)
                                    : HomeContent(homeData: homeData);
                              },
                              loading: () => const Center(
                                  child: CircularProgressIndicator()),
                              error: (error, stack) => Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Error: $error'),
                                    ElevatedButton(
                                      onPressed: () =>
                                          ref.refresh(homeDataProvider),
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Padding(
                            //   padding: EdgeInsets.symmetric(
                            //       horizontal: isMobile
                            //           ? 20
                            //           : isTablet
                            //               ? 24
                            //               : 122),
                            //   child: _videosInitialized
                            //       ? TerminologyAndExerciseWidget(
                            //           width: constraints.maxWidth,
                            //           testimonialChewieController: _videoManager
                            //               .testimonialChewieController!,
                            //           expertiseChewieController: _videoManager
                            //               .expertiseChewieController!,
                            //           isTestimonialMuted: true,
                            //           isExpertiseMuted: true,
                            //         )
                            //       : Container(
                            //           height: 240,
                            //           decoration: BoxDecoration(
                            //             color: Colors.grey[200],
                            //             borderRadius: BorderRadius.circular(8),
                            //           ),
                            //           child: const Center(
                            //             child: CircularProgressIndicator(),
                            //           ),
                            //         ),
                            // ),
                            verticalSpaceLarge120,
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: AnimatedTextCarousel(
                                isMobileDevice: isMobile,
                                isTablet: isTablet,
                              ),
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
                          homeDataAsync.when(
                            data: (homeData) {
                              if (homeData == null) {
                                return const Center(
                                    child: Text('Failed to load home data'));
                              }
                              return HomeContent(
                                homeData: homeData,
                              );
                            },
                            loading: () => const Center(
                                child: CircularProgressIndicator()),
                            error: (error, stack) => Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Error: $error'),
                                  ElevatedButton(
                                    onPressed: () =>
                                        ref.refresh(homeDataProvider),
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Padding(
                          //   padding: const EdgeInsets.symmetric(horizontal: 16),
                          //   child: _videosInitialized
                          //       ? RunningVideoCard(
                          //           screenWidth:
                          //               MediaQuery.of(context).size.width,
                          //           chewieController: _videoManager
                          //               .expertiseChewieController!,
                          //           isMuted: true,
                          //           isMobile: isMobile)
                          //       : Container(
                          //           width: double.infinity,
                          //           height: 240,
                          //           decoration: BoxDecoration(
                          //             gradient: const LinearGradient(
                          //               colors: [
                          //                 Color(0xff61007D),
                          //                 Color(0xffB000E3)
                          //               ],
                          //               begin: Alignment.topCenter,
                          //               end: Alignment.bottomCenter,
                          //             ),
                          //             borderRadius: BorderRadius.circular(8),
                          //           ),
                          //           child: const Center(
                          //             child: CircularProgressIndicator(
                          //               color: Colors.white,
                          //             ),
                          //           ),
                          //         ),
                          // ),
                          // verticalSpaceLarge,
                          // FeaturedTaskCard(
                          //     screenWidth: MediaQuery.of(context).size.width,
                          //     isMobile: isMobile),
                          // verticalSpaceLarge,

                          // Removed video cards to prevent crashes - using images instead
                          // Container(
                          //   height: 200,
                          //   margin: const EdgeInsets.symmetric(horizontal: 16),
                          //   decoration: BoxDecoration(
                          //     gradient: const LinearGradient(
                          //       colors: [Color(0xff61007D), Color(0xffB000E3)],
                          //       begin: Alignment.topCenter,
                          //       end: Alignment.bottomCenter,
                          //     ),
                          //     borderRadius: BorderRadius.circular(8),
                          //   ),
                          //   child: const Center(
                          //     child: Text(
                          //       'Customer Testimonials\n(videos are preventing crashes)',
                          //       textAlign: TextAlign.center,
                          //       style: TextStyle(
                          //         color: Colors.white,
                          //         fontSize: 16,
                          //         fontWeight: FontWeight.w500,
                          //       ),
                          //     ),
                          //   ),
                          // ),
                          // verticalSpaceLarge,
                          // const TodayDiscountedServices(),
                          // verticalSpaceLarge,
                          // AnimatedTextCarousel(
                          //     isMobileDevice: isMobile, isTablet: isTablet),
                          // verticalSpaceLarge,
                          // ScrollingServices(width: MediaQuery.of(context).size.width),
                          // verticalSpaceLarge,
                          // InteriorDesignServices(width: MediaQuery.of(context).size.width),
                          // verticalSpaceMedium,
                          // const ServiceCategoryBar(),
                          // verticalSpaceMedium,
                          // Container(
                          //   padding: const EdgeInsets.symmetric(vertical: 24),
                          //   color: const Color(0xffF2F2F2),
                          //   child: Column(
                          //     children: [
                          //       const EnterpriseSolutionCard(),
                          //       verticalSpaceMedium,
                          //       const TodayDiscountedServices(),
                          //     ],
                          //   ),
                          // ),
                          // verticalSpaceMedium,
                          // const DemandTaskWidget(),
                          // verticalSpaceMedium
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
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
              const CartIconWithCount(),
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

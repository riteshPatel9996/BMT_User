import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/provider/fcm_notification_provider.dart';
import 'package:bookmytask/feature/home/screens/sub_view/home_content.dart';
import 'package:bookmytask/feature/home/screens/sub_view/home_content_web.dart';
import 'package:bookmytask/feature/home/widgets/app_promotion.dart';
import 'package:bookmytask/feature/home/widgets/discount_sercvices_widget.dart';
import 'package:bookmytask/feature/home/widgets/home_app_bar.dart';
import 'package:bookmytask/feature/home/widgets/location_button_widget.dart';
import 'package:bookmytask/feature/home/widgets/search_bar_home.dart';
import 'package:bookmytask/feature/home/widgets/top_nav_bar_web.dart';
import 'package:bookmytask/feature/home/widgets/web_footer_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../core/provider/guest_login_provider.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/widgets/loader.dart';
import '../../../core/exceptions/failure.dart';
import '../../task/widgets/cart_icon_with_count.dart';
import '../providers/home_data_provider.dart';

@RoutePage()
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> with RouteAware {
  final GlobalKey _pageWrapperKey = GlobalKey();
  final SearchBarHomeController _searchBarController = SearchBarHomeController();
  final ScrollController _webScrollController = ScrollController();
  final ScrollController _mobileScrollController = ScrollController();
  bool _hasRequestedNotificationPermission = false;

  @override
  void initState() {
    super.initState();
    
    // Add scroll listeners to close search bar when scrolling
    _webScrollController.addListener(_onScroll);
    _mobileScrollController.addListener(_onScroll);
    
    // Request notification permission when user first visits home page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestNotificationPermissionIfNeeded();
      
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
  void dispose() {
    _webScrollController.dispose();
    _mobileScrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Close search bar when scrolling
    _searchBarController.closeSearchBar();
  }

  @override
  void didPopNext() {
    // Called when returning to this page from another page
    super.didPopNext();
  }

  @override
  void didPushNext() {
    // Called when navigating away from this page
    _searchBarController.closeSearchBar();
    super.didPushNext();
  }

  Future<void> _requestNotificationPermissionIfNeeded() async {
    if (_hasRequestedNotificationPermission) return;
    
    try {
      _hasRequestedNotificationPermission = true;
      
      // Request notification permission
      final fcmService = ref.read(fcmNotificationServiceProvider);
      final hasPermission = await fcmService.requestPermissionsWhenNeeded();
      
      if (hasPermission) {
        debugPrint('Notification permission granted on home page');
      } else {
        debugPrint('Notification permission denied on home page');
      }
    } catch (e) {
      debugPrint('Error requesting notification permission: $e');
    }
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
                        controller: _webScrollController,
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
                              child: SearchBarHome(controller: _searchBarController),
                            ),
                            verticalSpaceMediumLarge,
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: isMobile ? 8.0 : 121),
                              child: const DiscountServicesWidget(),
                            ),
                            const SizedBox(
                              height: 69,
                            ),
                            homeDataAsync.when(
                              data: (homeData) {
                                return isDesktop
                                    ? HomeContentWeb(homeData: homeData)
                                    : HomeContent(homeData: homeData);
                              },
                              loading: () => const Center(
                                  child: CircularProgressIndicator()),
                              error: (error, stack) {
                                // Extract error message from Failure if it's a Failure object
                                String errorMessage = 'Server error, please try again later';
                                if (error is Failure) {
                                  // Check if it's a connection error
                                  if (error.errorCode == 0 && 
                                      (error.message?.toLowerCase().contains('connection') == true ||
                                       error.message?.toLowerCase().contains('network') == true ||
                                       error.message?.toLowerCase().contains('internet') == true)) {
                                    errorMessage = 'Connection error. Please check your internet connection and try again.';
                                  } else if (error.message != null && error.message!.isNotEmpty) {
                                    errorMessage = error.message!;
                                  }
                                } else {
                                  errorMessage = error.toString();
                                }
                                
                                return CommonErrorWidget(
                                  onRetry: () => ref.refresh(homeDataProvider),
                                );
                              },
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
                            //
                            // verticalSpaceLarge120,
                            // const TodayDiscountedServices(),
                            // verticalSpaceLarge120,
                            // const MembershipCard(),
                            // verticalSpaceLarge120,
                            // ScrollingServices(width: constraints.maxWidth),
                            // verticalSpaceLargest,
                            // InteriorDesignServices(width: constraints.maxWidth),
                            // verticalSpaceLarge100,
                            // const ServiceCategoryBar(),
                            // verticalSpaceMediumLarge,
                            // Container(
                            //   color: const Color(0XFFF2F2F2),
                            //   child: Padding(
                            //     padding: EdgeInsets.symmetric(
                            //         horizontal: isMobile
                            //             ? 16
                            //             : isTablet
                            //                 ? 24
                            //                 : 120,
                            //         vertical: isMobile
                            //             ? 24
                            //             : isTablet
                            //                 ? 30
                            //                 : 60),
                            //     child: Column(
                            //       children: [
                            //         const EnterpriseSolutionCard(),
                            //         verticalSpaceLargest,
                            //         const EnterpriseTasks(),
                            //       ],
                            //     ),
                            //   ),
                            // ),
                            // verticalSpaceLarge100,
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
                      controller: _mobileScrollController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 16 : 267,
                            ),
                            child: SearchBarHome(controller: _searchBarController),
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
                              return HomeContent(
                                homeData: homeData,
                              );
                            },
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (error, stack) {
                              // Extract error message from Failure if it's a Failure object
                              String errorMessage = 'Server error, please try again later';
                              if (error is Failure) {
                                // Check if it's a connection error
                                if (error.errorCode == 0 && 
                                    (error.message?.toLowerCase().contains('connection') == true ||
                                     error.message?.toLowerCase().contains('network') == true ||
                                     error.message?.toLowerCase().contains('internet') == true)) {
                                  errorMessage = 'Connection error. Please check your internet connection and try again.';
                                } else if (error.message != null && error.message!.isNotEmpty) {
                                  errorMessage = error.message!;
                                }
                              } else {
                                errorMessage = error.toString();
                              }
                              
                              return CommonErrorWidget(
                                onRetry: () => ref.refresh(homeDataProvider),
                              );
                            },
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
                          //         fontSize: 16.sp,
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
          LocationButtonWidget(
            fallbackText: 'Home',
            textStyle: appTextTheme.titleSmall?.copyWith(
              fontSize: 16.sp,
              color: AppColors.secondary,
            ),
            iconHeight: 8,
            iconWidth: 8,
            iconColor: AppColors.secondary,
          ),
          const Spacer(),
          Row(
            children: [
              const CartIconWithCount(),
              horizontalSpaceMedium,
              InkWell(
                onTap: () {
                  if (AuthGuard.requireAuth(context, ref)) {
                    context.router.push(BottomNavBarRoute(currentIndex: 2));
                  }
                  // context.router.push(BottomNavBarRoute(currentIndex: 2));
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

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
import 'package:bookmytask/feature/home/widgets/search_bar_home.dart';
import 'package:bookmytask/feature/home/widgets/top_nav_bar_web.dart';
import 'package:bookmytask/feature/home/widgets/web_footer_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../core/constants/paths.dart';
import '../../../core/provider/guest_login_provider.dart';
import '../../../core/router/app_router.gr.dart';
import '../../task/widgets/cart_icon_with_count.dart';
import '../../task/widgets/sub_widget/saved_address_task_widget.dart';
import '../../task/providers/booking_notifier.dart';
import '../../profile/provider/fetch_address_provider.dart';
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
  String? _currentLocationAddressName;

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
                                if (homeData == null) {
                                  return const Center(child: Text('Failed to load home data'));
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
                              if (homeData == null) {
                                return const Center(
                                    child: Text('Failed to load home data'));
                              }
                              return HomeContent(
                                homeData: homeData,
                              );
                            },
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (error, stack) => Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Error: $error'),
                                  ElevatedButton(
                                    onPressed: () =>ref.refresh(homeDataProvider),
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
    final bookingData = ref.watch(bookingProvider);
    final addressesAsync = ref.watch(addressProvider);
    
    // Trigger current location fetch if needed when addresses are loaded
    addressesAsync.whenData((addresses) {
      if (addresses.isEmpty && _currentLocationAddressName == null) {
        _getCurrentLocationAddress();
      }
    });
    
    // Determine which address name to display
    // First priority: Check if there's a selected address in bookingProvider (when user selects from modal)
    // Second priority: Check saved addresses (first address)
    // Third priority: Use current location address
    // Fallback: Show "Home"
    String displayName = 'Home';
    
    // First priority: Check bookingProvider for selected address
    if (bookingData.address?.addressName != null && 
        bookingData.address!.addressName!.isNotEmpty) {
      displayName = bookingData.address!.addressName!;
    } else {
      // Second priority: Check saved addresses
      displayName = addressesAsync.when(
        data: (addresses) {
          if (addresses.isNotEmpty && 
              addresses.first.addressName != null && 
              addresses.first.addressName!.isNotEmpty) {
            return addresses.first.addressName!;
          } else {
            // Third priority: If no saved addresses, use current location address
            if (_currentLocationAddressName == null) {
              _getCurrentLocationAddress();
            }
            return _currentLocationAddressName ?? 'Home';
          }
        },
        loading: () {
          // While loading, try to get current location if not already fetched
          if (_currentLocationAddressName == null) {
            _getCurrentLocationAddress();
          }
          return _currentLocationAddressName ?? 'Home';
        },
        error: (_, __) {
          // On error, try to get current location
          if (_currentLocationAddressName == null) {
            _getCurrentLocationAddress();
          }
          return _currentLocationAddressName ?? 'Home';
        },
      );
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const SavedAddressModelSheet(),
              );
            },
            child: Row(
              children: [
                Text(
                  displayName,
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

  Future<void> _getCurrentLocationAddress() async {
    if (_currentLocationAddressName != null) return; // Already fetched
    
    try {
      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || 
            permission == LocationPermission.deniedForever) {
          return;
        }
      }

      // Get current position
      Position? position;
      try {
        if (!kIsWeb) {
          position = await Geolocator.getLastKnownPosition();
        }
        if (position == null) {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 5),
          );
        }
      } catch (e) {
        debugPrint('Error getting position: $e');
        return;
      }

      // Get address from coordinates
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        
        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          // Combine location name and city name
          List<String> addressParts = [];
          
          // Get location name (subLocality or name)
          if (place.subLocality != null && place.subLocality!.isNotEmpty) {
            addressParts.add(place.subLocality!);
          } else if (place.name != null && place.name!.isNotEmpty) {
            addressParts.add(place.name!);
          }
          
          // Get city name (locality)
          if (place.locality != null && place.locality!.isNotEmpty) {
            addressParts.add(place.locality!);
          }
          
          // Combine location name and city name
          if (addressParts.isNotEmpty) {
            final combinedName = addressParts.join(', ');
            if (mounted) {
              setState(() {
                _currentLocationAddressName = combinedName;
              });
            }
          }
        }
      } catch (e) {
        debugPrint('Error getting address from coordinates: $e');
      }
    } catch (e) {
      debugPrint('Error getting current location address: $e');
    }
  }
}

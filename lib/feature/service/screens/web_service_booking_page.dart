import 'dart:async';

import 'package:bookmytask/feature/home/widgets/app_promotion.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/user/model/user_model_api.dart';
import 'package:flutter/material.dart';
import 'package:auto_route/annotations.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/utility/design_utility.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/widgets/web_footer_section.dart';
import '../../profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import '../web_widgets/service_booking_body.dart';

@RoutePage()
class WebCartPage extends StatelessWidget {
  const 
  WebCartPage(
      {super.key,
      required this.isLoading,
      required this.service,
      required this.categoryId,
      required this.isFromPackage,
      required this.optionId,
      required this.packageId,
      required this.canEditAddons,
      this.packageBookingId,
      required this.userData,
      required this.isPackageServiceBooking});
  final bool isLoading;
  final ServiceModel service;
  final UserDetailsModel userData;
  final int categoryId;
  final int? optionId;
  final bool isFromPackage;
  final int? packageId;
  final bool canEditAddons;
  final int? packageBookingId;
  final bool isPackageServiceBooking;

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const BookingPageShimmer()
        : Column(
            children: [
              const TopNavBarWeb(),
              verticalSpaceMediumLarge,
              const ProfileSubHeaderCommon(),
              verticalSpaceMediumLarge,
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ServiceBookingBody(
                          service: service,
                          categoryId: categoryId,
                          isFromPackage: isFromPackage,
                          optionId: optionId,
                          packageId: packageId,
                          canEditAddons: canEditAddons,
                          packageBookingId: packageBookingId,
                          isPackageServiceBooking: isPackageServiceBooking, userData: userData,),
                      verticalSpaceLarge100,
                      verticalSpaceLarge200,
                      const AppPromotion(),
                      verticalSpaceLarge100,
                      const WebFooterSection()
                    ],
                  ),
                ),
              ),
            ],
          );
  }
}

class BookingPageShimmer extends StatefulWidget {
  const BookingPageShimmer({Key? key}) : super(key: key);

  @override
  State<BookingPageShimmer> createState() => _BookingPageShimmerState();
}

class _BookingPageShimmerState extends State<BookingPageShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
              left: isMobile
                  ? 16
                  : isTablet
                      ? 32
                      : 121,
              right: isMobile
                  ? 16
                  : isTablet
                      ? 32
                      : 121,
              top: 121),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Section
              Expanded(
                flex: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Timeline Steps
                      _buildTimelineSteps(),
                      const SizedBox(height: 40),
                      // Payment Button
                      _buildShimmerBox(
                        width: double.infinity,
                        height: 50,
                        borderRadius: 8,
                      ),
                      const SizedBox(height: 30),
                      // Checkboxes
                      _buildCheckboxSection(),
                      const SizedBox(height: 30),
                      // Policy Text
                      _buildShimmerBox(
                        width: 200,
                        height: 16,
                        borderRadius: 4,
                      ),
                      const SizedBox(height: 12),
                      _buildShimmerBox(
                        width: double.infinity,
                        height: 14,
                        borderRadius: 4,
                      ),
                      const SizedBox(height: 8),
                      _buildShimmerBox(
                        width: 250,
                        height: 14,
                        borderRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // Right Section
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    // Service Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildShimmerBox(
                                width: 150,
                                height: 20,
                                borderRadius: 4,
                              ),
                              _buildShimmerBox(
                                width: 60,
                                height: 16,
                                borderRadius: 4,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildShimmerBox(
                            width: 120,
                            height: 14,
                            borderRadius: 4,
                          ),
                          const SizedBox(height: 20),
                          _buildShimmerBox(
                            width: double.infinity,
                            height: 12,
                            borderRadius: 4,
                          ),
                          const SizedBox(height: 8),
                          _buildShimmerBox(
                            width: double.infinity,
                            height: 12,
                            borderRadius: 4,
                          ),
                          const SizedBox(height: 8),
                          _buildShimmerBox(
                            width: 200,
                            height: 12,
                            borderRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Club Membership Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildShimmerBox(
                                width: 120,
                                height: 18,
                                borderRadius: 4,
                                color: Colors.white.withOpacity(0.3),
                              ),
                              _buildShimmerBox(
                                width: 80,
                                height: 16,
                                borderRadius: 4,
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildShimmerBox(
                            width: 180,
                            height: 14,
                            borderRadius: 4,
                            color: Colors.white.withOpacity(0.3),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildShimmerBox(
                                width: 140,
                                height: 16,
                                borderRadius: 4,
                                color: Colors.white.withOpacity(0.3),
                              ),
                              _buildShimmerBox(
                                width: 70,
                                height: 32,
                                borderRadius: 16,
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Note Section
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          _buildShimmerBox(
                            width: 24,
                            height: 24,
                            borderRadius: 4,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildShimmerBox(
                              width: double.infinity,
                              height: 16,
                              borderRadius: 4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Tasks Section
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildShimmerBox(
                            width: 200,
                            height: 18,
                            borderRadius: 4,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: List.generate(
                              4,
                              (index) => Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(
                                    right: index < 3 ? 12 : 0,
                                  ),
                                  child: _buildShimmerBox(
                                    width: double.infinity,
                                    height: 80,
                                    borderRadius: 8,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineSteps() {
    return Column(
      children: List.generate(3, (index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 32),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline dot and line
              Column(
                children: [
                  _buildShimmerBox(
                    width: 36,
                    height: 36,
                    borderRadius: 18,
                  ),
                  if (index < 2)
                    Container(
                      width: 2,
                      height: 40,
                      color: Colors.grey[200],
                      margin: const EdgeInsets.only(top: 8),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    _buildShimmerBox(
                      width: 120,
                      height: 14,
                      borderRadius: 4,
                    ),
                    const SizedBox(height: 8),
                    _buildShimmerBox(
                      width: 180,
                      height: 16,
                      borderRadius: 4,
                    ),
                    const SizedBox(height: 6),
                    _buildShimmerBox(
                      width: 240,
                      height: 12,
                      borderRadius: 4,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildCheckboxSection() {
    return Column(
      children: List.generate(2, (index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildShimmerBox(
                width: 18,
                height: 18,
                borderRadius: 3,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildShimmerBox(
                  width: double.infinity,
                  height: 14,
                  borderRadius: 4,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildShimmerBox({
    required double width,
    required double height,
    required double borderRadius,
    Color? color,
  }) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              colors: color != null
                  ? [
                      color,
                      color.withOpacity(0.5),
                      color,
                    ]
                  : [
                      Colors.grey[300]!,
                      Colors.grey[100]!,
                      Colors.grey[300]!,
                    ],
              stops: const [0.0, 0.5, 1.0],
              begin: Alignment(-1.0 + _animation.value, 0.0),
              end: Alignment(1.0 + _animation.value, 0.0),
            ),
          ),
        );
      },
    );
  }
}

// Usage Example
class BookingPage extends StatefulWidget {
  const BookingPage({Key? key}) : super(key: key);

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    // Simulate loading delay
    Timer(const Duration(seconds: 3), () {
      setState(() {
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const BookingPageShimmer()
        : const ActualBookingPage(); // Your actual booking page widget
  }
}

// Placeholder for actual booking page
class ActualBookingPage extends StatelessWidget {
  const ActualBookingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Actual Booking Page Content'),
      ),
    );
  }
}

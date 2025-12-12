import 'package:flutter/material.dart';
import 'package:bookmytask/core/widgets/shimmer_base.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:responsive_framework/responsive_framework.dart';


class BookingCardShimmer extends StatelessWidget {
  const BookingCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      shrinkWrap: true,
      itemCount: 6,
      itemBuilder: (context, index) {
        return const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: BookingCardShimmerItem(),
        );
      },
    );
  }
}


class BookingCardShimmerItem extends StatelessWidget {
  const BookingCardShimmerItem({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section
          isDesktopView 
              ? _buildDesktopHeaderShimmer()
              : _buildMobileHeaderShimmer(),
          
          verticalSpaceRegular,
          const ShimmerBase(
            child: Divider(
              height: 0,
              color: Colors.white,
            ),
          ),
          verticalSpaceRegular,
          
          // Task info card
          _taskInfoCardShimmer(),
          
          verticalSpaceRegular,
          const ShimmerBase(
            child: Divider(
              height: 0,
              color: Colors.white,
            ),
          ),
          
          // Rating section for mobile
          if (!isDesktopView)
            _ratingShimmer(),
            
          const ShimmerBase(
            child: Divider(
              height: 0,
              color: Colors.white,
            ),
          ),
          verticalSpaceRegular,
          
          // Bottom action buttons
          isDesktopView 
              ? _buildDesktopActionButtonsShimmer()
              : _buildActionButtonsShimmer(false),
        ],
      ),
    );
  }

  Widget _buildDesktopHeaderShimmer() {
    return ShimmerBase(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _shimmerTextBlock(16, 120), // Booking #ID
              horizontalSpaceRegular,
              _shimmerTextBlock(14, 180), // Location and Date
            ],
          ),
          Row(
            children: [
              Container(
                height: 16,
                width: 16,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              horizontalSpaceTiny,
              _shimmerTextBlock(14, 60), // Status
              horizontalSpaceSmall,
              _shimmerTextBlock(14, 80), // Price
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileHeaderShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBase(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _shimmerTextBlock(16, 120), // Booking #ID
              _shimmerTextBlock(14, 80), // Date
            ],
          ),
        ),
        verticalSpaceRegular,
        ShimmerBase(
          child: Row(
            children: [
              Container(
                height: 16,
                width: 16,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              horizontalSpaceTiny,
              _shimmerTextBlock(14, 60), // Status
              horizontalSpaceSmall,
              _shimmerTextBlock(14, 80), // Price
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopActionButtonsShimmer() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ratingShimmer(),
        _buildActionButtonsShimmer(true),
      ],
    );
  }

  Widget _buildActionButtonsShimmer(bool isDesktop) {
    return ShimmerBase(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: isDesktop ? 56 : 48,
            width: isDesktop ? 150 : 130,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.primary),
            ),
          ),
          horizontalSpaceRegular,
          Container(
            height: isDesktop ? 56 : 48,
            width: isDesktop ? 140 : 120,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shimmerTextBlock(double height, double width) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _taskInfoCardShimmer() {
    return ShimmerBase(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE0E0E0)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 32,
              width: 32,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            horizontalSpaceRegular,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerTextBlock(16, 100), // Category name
                verticalSpaceTiny,
                _shimmerTextBlock(14, 150), // Service name
                verticalSpaceTiny,
                _shimmerTextBlock(14, 80), // Duration
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _ratingShimmer() {
    return ShimmerBase(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            _shimmerTextBlock(16, 80), // Rating text
            horizontalSpaceSmall,
            Row(
              children: List.generate(
                5,
                (index) => const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(Icons.star_border_outlined, size: 20)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:bookmytask/core/widgets/shimmer_base.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/theme/app_colors.dart';

class PlanCardShimmer extends StatelessWidget {
  const PlanCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      shrinkWrap: true,
      itemCount: 3,
      itemBuilder: (context, index) {
        return const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: PlanCardShimmerItem(),
        );
      },
    );
  }
}

class PlanCardShimmerItem extends StatelessWidget {
  const PlanCardShimmerItem({super.key});

  @override
  Widget build(BuildContext context) {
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
          ShimmerBase(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _shimmerTextBlock(16, 120), // Booking #ID
                _shimmerTextBlock(14, 80), // Date
              ],
            ),
          ),
          verticalSpaceSmall,
          ShimmerBase(
            child: _shimmerTextBlock(20, 100), // Price
          ),
          verticalSpaceSmall,
          const ShimmerBase(
            child: Divider(
              height: 0,
              color: Colors.white,
            ),
          ),
          verticalSpaceSmall,
          ShimmerBase(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerTextBlock(16, 150), // Package name
                verticalSpaceSmall,
                _shimmerTextBlock(14, 200), // Category names
              ],
            ),
          ),
          verticalSpaceRegular,
          _progressIndicatorShimmer(),
          verticalSpaceRegular,
          const ShimmerBase(
            child: Divider(
              height: 0,
              color: Colors.white,
            ),
          ),
          verticalSpaceRegular,
          _ratingShimmer(),
          const ShimmerBase(
            child: Divider(
              height: 0,
              color: Colors.white,
            ),
          ),
          verticalSpaceRegular,
          ShimmerBase(
            child: Row(
              children: [
                Container(
                  height: 48,
                  width: 130,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary),
                  ),
                ),
                horizontalSpaceRegular,
                Container(
                  height: 48,
                  width: 120,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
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

  Widget _progressIndicatorShimmer() {
    return ShimmerBase(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _shimmerTextBlock(14, 80), // Primary used/total
              _shimmerTextBlock(14, 60), // Secondary used/total
            ],
          ),
          verticalSpaceSmall,
          Container(
            height: 8,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          verticalSpaceSmall,
          Align(
            alignment: Alignment.centerRight,
            child: _shimmerTextBlock(14, 120), // Expiry date
          ),
        ],
      ),
    );
  }

  Widget _ratingShimmer() {
    return ShimmerBase(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _shimmerTextBlock(16, 80), // Rating text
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

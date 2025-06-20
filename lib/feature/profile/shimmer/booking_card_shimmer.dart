import 'package:flutter/material.dart';
import 'package:bookmytask/core/widgets/shimmer_base.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/theme/app_colors.dart';


class BookingCardShimmer extends StatelessWidget {
  const BookingCardShimmer({super.key});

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
          verticalSpaceRegular,
          const ShimmerBase(
            child: Divider(
              height: 0,
              color: Colors.white,
            ),
          ),
          verticalSpaceRegular,
          _taskInfoCardShimmer(),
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _shimmerTextBlock(16, 80), // Rating text
            Row(
              children: List.generate(
                5,
                (index) => const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(Icons.star_border_outlined,size: 20,)

                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

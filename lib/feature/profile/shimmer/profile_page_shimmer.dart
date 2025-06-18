import 'package:flutter/material.dart';
import 'package:bookmytask/core/widgets/shimmer_base.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';

class ProfilePageShimmer extends StatelessWidget {
  const ProfilePageShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SymmetricPadding(
        vertical: 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBase(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _shimmerTextBlock(20, 150),
                      SvgPicture.asset(
                        SvgPaths.editIcon,
                        color: const Color(0xffCACACA),
                      )
                    ],
                  ),
                  verticalSpaceTiny,
                  _shimmerTextBlock(16, 120),
                ],
              ),
            ),

            verticalSpaceMediumLarge,

            ShimmerBase(
              child: Column(
                children: [
                  Row(
                    children: [
                      _shimmerInfoCard(
                        [AppColors.primary, const Color(0xFFB000E3)],
                        [
                          _shimmerTextBlock(25, 95),
                          verticalSpaceSmall,
                          _shimmerTextBlock(16, 80),
                          verticalSpaceRegular,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _shimmerTextBlock(14, 100),
                              horizontalSpaceTiny,
                              _shimmerTextBlock(16, 16),
                            ],
                          ),
                        ],
                      ),
                      horizontalSpaceSmall,
                      _shimmerInfoCard(
                        [const Color(0xffFFBB00), const Color(0xffFF9800)],
                        [
                          _shimmerTextBlock(16, 120),
                          verticalSpaceSmall,
                          _shimmerTextBlock(16, 40),
                          verticalSpaceRegular,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _shimmerTextBlock(14, 80),
                              horizontalSpaceTiny,
                              _shimmerTextBlock(16, 16),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  verticalSpaceSmall,
                  Row(
                    children: [
                      _shimmerInfoCard(
                        [AppColors.primary, const Color(0xFFB000E3)],
                        [
                          _shimmerTextBlock(25, 95),
                          verticalSpaceSmall,
                          _shimmerTextBlock(16, 80),
                          verticalSpaceRegular,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _shimmerTextBlock(14, 100),
                              horizontalSpaceTiny,
                              _shimmerTextBlock(16, 16),
                            ],
                          ),
                        ],
                      ),
                      horizontalSpaceSmall,
                      _shimmerInfoCard(
                        [const Color(0xffFFBB00), const Color(0xffFF9800)],
                        [
                          _shimmerTextBlock(16, 120),
                          verticalSpaceSmall,
                          _shimmerTextBlock(16, 40),
                          verticalSpaceRegular,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _shimmerTextBlock(14, 80),
                              horizontalSpaceTiny,
                              _shimmerTextBlock(16, 16),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            verticalSpaceMediumLarge,

            ...List.generate(10, (i) => Column(
              children: [
                _shimmerListTile(),
                if (i < 9)
                  const ShimmerBase(
                    child: Divider(thickness: 2, height: 1, color: Colors.white),
                  ),
                if (i < 9) verticalSpaceSmall,
              ],
            )),
          ],
        ),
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

  Widget _shimmerInfoCard(List<Color> gradientColors, List<Widget> children) {
    return Expanded(
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: children,
          ),
        ),
      ),
    );
  }

  Widget _shimmerListTile() {
    return ShimmerBase(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            horizontalSpaceSmall,
            _shimmerTextBlock(20, 180),
          ],
        ),
      ),
    );
  }

}

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_colors.dart';

class ShimmerBase extends StatelessWidget {
  const ShimmerBase({super.key, required this.child, this.showShimmer = true});

  final Widget child;
  final bool showShimmer;

  @override
  Widget build(BuildContext context) {
    if (!showShimmer) {
      return child;
    }
    return Shimmer.fromColors(
      baseColor:  AppColors.shimmerBaseColorLight,
      highlightColor: Colors.transparent,
      child: child,
    );
  }
}

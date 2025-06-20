import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class FractionalRatingStars extends StatelessWidget {
  final double rating;
  final double starSize;
  final Color starColor;
  final Color unfilledColor;

  const FractionalRatingStars({
    super.key,
    required this.rating,
    this.starSize = 20,
    required this.starColor,
    this.unfilledColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return _buildStar(index);
      }),
    );
  }

  Widget _buildStar(int index) {
    double starRating = rating - index;

    if (starRating >= 1.0) {
      // Full star
      return Icon(
        Icons.star,
        size: starSize,
        color: starColor,
      );
    } else if (starRating > 0.0) {
      // Partial star
      return Stack(
        children: [
          // Background unfilled star
          Icon(
            Icons.star_border,
            size: starSize,
            color: unfilledColor,
          ),
          // Filled portion
          ClipRect(
            clipper: _StarClipper(fillPercentage: starRating),
            child: Icon(
              Icons.star,
              size: starSize,
              color: starColor,
            ),
          ),
        ],
      );
    } else {
      // Empty star
      return Icon(
        Icons.star_border,
        size: starSize,
        color: unfilledColor,
      );
    }
  }
}

class _StarClipper extends CustomClipper<Rect> {
  final double fillPercentage;

  _StarClipper({required this.fillPercentage});

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * fillPercentage, size.height);
  }

  @override
  bool shouldReclip(CustomClipper<Rect> oldClipper) {
    return oldClipper != this;
  }
}

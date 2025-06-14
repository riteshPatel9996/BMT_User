import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/model/rating_model.dart';
import 'package:bookmytask/feature/profile/widgets/rating_modal_sheet.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/dialogs/rating_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/theme/text_theme.dart';

class BookingCard extends StatefulWidget {
  final String status;
  final int bookingId;
  final String scheduleSlot;
  final String? price;
  final List<ServiceInfo> services;
  final VoidCallback onBookingDetails;
  final VoidCallback onBookAgain;
  final RatingModel? rating;

  const BookingCard({
    super.key,
    required this.status,
    required this.bookingId,
    required this.scheduleSlot,
    this.price,
    required this.services,
    required this.onBookingDetails,
    required this.onBookAgain,
    this.rating,
  });

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {

  @override
  Widget build(BuildContext context) {
    final double displayRating = (widget.rating?.rating ?? 0).toDouble();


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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Booking #${widget.bookingId.toString()} ",
                style:
                    appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
              ),
              Text(
                widget.scheduleSlot,
                style: appTextTheme.labelMedium?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
            ],
          ),
          verticalSpaceRegular,
          Row(
            children: [
              SvgPicture.asset(
                widget.status == 'Cancelled' ? SvgPaths.incomplete : SvgPaths.logo,
                color: widget.status == 'Cancelled'
                    ? const Color(0xff6A6A6A)
                    : Colors.orange,
                height: 16,
                width: 16,
              ),
              horizontalSpaceTiny,
              Text(
                widget.status,
                style: appTextTheme.labelMedium?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              if (widget.price != null) ...[
                horizontalSpaceSmall,
                Text(
                  '| ₹ ${widget.price}',
                  style: appTextTheme.bodySmall
                      ?.copyWith(color: const Color(0xff6A6A6A)),
                ),
              ],
            ],
          ),
          verticalSpaceRegular,
          const Divider(
            height: 0,
            color: Color(0xffCACACA),
          ),
          verticalSpaceRegular,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: widget.services
                  .map((service) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ServiceCard(
                          icon: service.icon,
                          title: service.title,
                          serviceName: service.serviceName,
                          time: service.time,
                        ),
                      ))
                  .toList(),
            ),
          ),
          verticalSpaceRegular,
          const Divider(
            height: 0,
            color: Color(0xffCACACA),
          ),
          verticalSpaceRegular,
          InkWell(
            onTap: () {
              // Show rating dialog if no rating, otherwise show rating modal sheet
              if (displayRating == 0.0) {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => RatingDialog(
                    bookingId: widget.bookingId,
                  ),
                );
              } else {
                showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => RatingSuccessDialog(
             rating: widget.rating ?? RatingModel(),
                ),
                );
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rate your experience',
                  style: appTextTheme.titleSmall?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                horizontalSpaceSmall,
                FractionalRatingStars(
                  rating: displayRating,
                  starSize: 20,
                  starColor: AppColors.primary,
                ),
              ],
            ),
          ),
          verticalSpaceRegular,
          const Divider(
            height: 0,
            color: Color(0xffCACACA),
          ),
          verticalSpaceRegular,
          Row(
            children: [
              OutlinedButton(
                onPressed: () {
                  context.router.push(BookingDetailsRoute(bookingId:widget.bookingId));

                },
                style: ElevatedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 16.0),
                ),
                child:  Text('Booking details',style:appTextTheme.headlineSmall?.copyWith(color: AppColors.primary)),
              ),
              horizontalSpaceRegular,
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 16.0),
                ),
                onPressed: widget.onBookAgain,
                child:  Text('Book again',style:appTextTheme.headlineSmall?.copyWith(color: Colors.white) ,),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ServiceInfo {
  final IconData icon;
  final String title;
  final String serviceName;
  final String? time;

  ServiceInfo({
    required this.icon,
    required this.title,
    required this.serviceName,
     this.time,
  });
}

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String serviceName;
  final String? time;

   ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.serviceName,
     this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Icon(icon, size: 32, color: const Color(0xffDFC9E4)),
          horizontalSpaceRegular,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: appTextTheme.titleSmall?.copyWith(color: Colors.black)),
              verticalSpaceTiny,
              Text(
                serviceName,
                style: appTextTheme.bodySmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              verticalSpaceTiny,
              Text(
                time ?? "30 minutes",
                style: appTextTheme.bodySmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Custom widget for fractional star ratings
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

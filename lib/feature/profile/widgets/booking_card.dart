import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/model/rating_model.dart';
import 'package:bookmytask/feature/profile/model/service_booking_model.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/rating_section_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/theme/text_theme.dart';

class BookingCard extends StatefulWidget {
  final ServiceBookingModel booking;

  const BookingCard({
    super.key,
    required this.booking,
  });

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  @override
  Widget build(BuildContext context) {
    final double displayRating =
        (widget.booking.ratings?.rating ?? 0).toDouble();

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
                "Booking #${widget.booking.id.toString()} ",
                style:
                    appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
              ),
              Text(
                AppUtils.simpleFormatDate(widget.booking.createdAt),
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
                _formatStatus(widget.booking.status ?? '') == 'Cancelled'
                    ? SvgPaths.incomplete
                    : SvgPaths.logo,
                color: _formatStatus(widget.booking.status ?? '') == 'Cancelled'
                    ? const Color(0xff6A6A6A)
                    : Colors.orange,
                height: 16,
                width: 16,
              ),
              horizontalSpaceTiny,
              Text(
                _formatStatus(widget.booking.status ?? ''),
                style: appTextTheme.labelMedium?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              horizontalSpaceSmall,
              Text(
                '| ₹ ${widget.booking.pricingBreakdown.total.toString()}',
                style: appTextTheme.bodySmall
                    ?.copyWith(color: const Color(0xff6A6A6A)),
              ),
            ],
          ),
          verticalSpaceRegular,
          const Divider(
            height: 0,
            color: Color(0xffCACACA),
          ),
          verticalSpaceRegular,
          taskInfoCard(
              categoryName: widget.booking.category?.name ?? "",
              serviceName: widget.booking.service?.name ?? "",
              duration:
                  "${widget.booking.service?.avgDurationBookingDetails.toString()} hours"),
          verticalSpaceRegular,
          const Divider(
            height: 0,
            color: Color(0xffCACACA),
          ),
          RatingSectionWidget(
            bookingId: widget.booking.id ?? 0,
            displayRating: displayRating,
            ratingModel: widget.booking.ratings ?? RatingModel(),
          ),
          const Divider(
            height: 0,
            color: Color(0xffCACACA),
          ),
          verticalSpaceRegular,
          Row(
            children: [
              OutlinedButton(
                onPressed: () {
                  context.router
                      .push(BookingDetailsRoute(bookingId: widget.booking.id!));
                },
                style: ElevatedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16.0),
                ),
                child: Text('Booking details',
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: AppColors.primary)),
              ),
              horizontalSpaceRegular,
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16.0),
                ),
                onPressed: () {},
                child: Text(
                  'Book again',
                  style:
                      appTextTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatStatus(String status) {
    if (status == "pending_payment" || status == "payment_completed") {
      return "Booked";
    }
    if (status.isEmpty) return status;
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  Widget taskInfoCard(
      {required String categoryName,
      required String serviceName,
      required String duration}) {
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
          const Icon(Icons.electrical_services,
              size: 32, color: Color(0xffDFC9E4)),
          horizontalSpaceRegular,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(categoryName,
                  style:
                      appTextTheme.titleSmall?.copyWith(color: Colors.black)),
              verticalSpaceTiny,
              Text(
                serviceName,
                style: appTextTheme.bodySmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              verticalSpaceTiny,
              Text(
                duration,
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
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/widgets/rating_modal_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/text_theme.dart';
import '../screens/sub_screens/your_booking_and_plan/booking_details.dart';

class BookingCard extends StatefulWidget {
  final String status;
  final int bookingId;
  final String scheduleSlot;
  final String? price;
  final List<ServiceInfo> services;
  final VoidCallback onBookingDetails;
  final VoidCallback onBookAgain;

  const BookingCard({
    super.key,
    required this.status,
    required this.bookingId,
    required this.scheduleSlot,
    this.price,
    required this.services,
    required this.onBookingDetails,
    required this.onBookAgain,
  });

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  int _currentRating = 0;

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
              const SizedBox(width: 4),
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
                        ),
                      ))
                  .toList(),
            ),
          ),
          verticalSpaceRegular,
          const Divider(
            height: 0,
            color: Color(0xffCACACA),
          ),          verticalSpaceRegular,
          InkWell(
            onTap: (){
              RatingModalSheet.show(context);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rate your experience',
                  style: appTextTheme.titleSmall,
                ),
                horizontalSpaceSmall,
                //                  RatingModalSheet.show(context);
                Row(
                  children: List.generate(
                    5,
                    (index) => InkWell(
                      onTap: () {
                        setState(() {
                          _currentRating = index + 1;
                        });
                      },
                      child: Icon(
                        index < _currentRating ? Icons.star : Icons.star_border,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          verticalSpaceRegular,
          const Divider(
            height: 0,
            color: Color(0xffCACACA),
          ),          verticalSpaceRegular,
          Row(
            children: [
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>  BookingDetailsPage(bookingId:widget.bookingId ,),
                    ),
                  );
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

  ServiceInfo({
    required this.icon,
    required this.title,
    required this.serviceName,
  });
}

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String serviceName;

  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.serviceName,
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
                "30 minutes",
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

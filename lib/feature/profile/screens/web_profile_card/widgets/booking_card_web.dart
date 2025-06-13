import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/contact_details_widget.dart';
import '../booking_details_web.dart';
import '../dialogs/rating_dialog.dart';

class PlansBookingCardWeb extends StatefulWidget {
  PlansBookingCardWeb({super.key, this.isClubCard = false});
  bool? isClubCard;

  @override
  State<PlansBookingCardWeb> createState() => _BookingDetailsCardState();
}

class _BookingDetailsCardState extends State<PlansBookingCardWeb> {
  int _currentRating = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.isClubCard == true ? null : Colors.white,
          gradient: widget.isClubCard == true
              ? const LinearGradient(colors: [
                  Color(0xff61007D),
                  Color(0xffB000E3),
                ])
              : null,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  "Booking #21938",
                  style: appTextTheme.titleSmall?.copyWith(
                      color: widget.isClubCard == true
                          ? Colors.white
                          : AppColors.primary),
                ),
                const Spacer(),
                Text(
                  "₹1100",
                  style: appTextTheme.labelMedium?.copyWith(
                    color: widget.isClubCard == true
                        ? Colors.white
                        : const Color(0xFF6A6A6A),
                  ),
                ),
              ],
            ),
            verticalSpaceRegular,
            Divider(
              color: widget.isClubCard == true
                  ? Colors.white
                  : const Color(0xff6A6A6A),
            ),
            verticalSpaceRegular,
            widget.isClubCard == true
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SvgPicture.asset(SvgPaths.bookMyTaskClubGroupIcon),
                      Text(
                        "Valid until 22 Jun 2024",
                        style: appTextTheme.bodySmall
                            ?.copyWith(color: Colors.white),
                      )
                    ],
                  )
                :  PlanDetailsSection(
              price: "23",
               service:"demo",
            ),
            verticalSpaceRegular,
            Divider(
              color: widget.isClubCard == true
                  ? Colors.white
                  : const Color(0xff6A6A6A),
            ),
            verticalSpaceRegular,
            Row(
              children: [
                Text(
                  'Rate your experience',
                  style: appTextTheme.titleSmall?.copyWith(
                      color: widget.isClubCard == true
                          ? Colors.white
                          : AppColors.primary),
                ),
                horizontalSpaceSmall,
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
                          index < _currentRating
                              ? Icons.star
                              : Icons.star_border,
                          size: 20,
                          color: widget.isClubCard == true
                              ? Colors.white
                              : AppColors.primary),
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                            color: widget.isClubCard == true
                                ? Colors.white
                                : AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                            widget.isClubCard == true
                                ? "Explore benefits"
                                : 'Plan details',
                            style: appTextTheme.labelMedium?.copyWith(
                                color: widget.isClubCard == true
                                    ? Colors.white
                                    : AppColors.primary)),
                      ),
                    ),
                    horizontalSpaceRegular,
                    widget.isClubCard == true
                        ? Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: const LinearGradient(colors: [
                                  Color(0xffFFEA75),
                                  Color(0xffBD7611)
                                ])),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: Text(
                                "Book now",
                                style: appTextTheme.labelMedium
                                    ?.copyWith(color: AppColors.primary),
                              ),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff61007D),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 16),
                            ),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Text(
                                'Book now',
                                style: appTextTheme.labelMedium
                                    ?.copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                  ],
                ),
              ],
            ),
          ],
        ));
  }
}

class BookingCardWeb extends StatefulWidget {
  final String status;
  final String? price;
  final List<ServiceInfo> services;
  final VoidCallback onBookingDetails;
  final VoidCallback onBookAgain;

  const BookingCardWeb({
    super.key,
    required this.status,
    this.price,
    required this.services,
    required this.onBookingDetails,
    required this.onBookAgain,
  });

  @override
  State<BookingCardWeb> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCardWeb> {
  int _currentRating = 0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
        final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Booking #21938',
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary),
                    ),
                    Text(
                      "Bandra, Mumbai | 23 Jun",
                      style: appTextTheme.labelMedium?.copyWith(
                        color: const Color(0xFF6A6A6A),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          widget.status == 'Cancelled'
                              ? SvgPaths.incomplete
                              : SvgPaths.logo,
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
                          const SizedBox(width: 4),
                          Text(
                            '| ${widget.price}',
                            style: appTextTheme.bodySmall
                                ?.copyWith(color: const Color(0xff6A6A6A)),
                          ),
                        ],
                      ],
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Booking #21938',
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary),
                    ),
                    horizontalSpaceSmall,
                    Text(
                      "Bandra, Mumbai | 23 Jun",
                      style: appTextTheme.labelMedium?.copyWith(
                        color: const Color(0xFF6A6A6A),
                      ),
                    ),
                    const Spacer(),
                    SvgPicture.asset(
                      widget.status == 'Cancelled'
                          ? SvgPaths.incomplete
                          : SvgPaths.logo,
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
                      const SizedBox(width: 4),
                      Text(
                        '| ${widget.price}',
                        style: appTextTheme.bodySmall
                            ?.copyWith(color: const Color(0xff6A6A6A)),
                      ),
                    ],
                  ],
                ),
              verticalSpaceRegular,
              const Divider(color: Color(0xffCACACA),height: 0,),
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
                              serviceName: "",
                            ),
                          ))
                      .toList(),
                ),
              ),
              verticalSpaceRegular,
              const Divider(color: Color(0xffCACACA),height: 0,),
              verticalSpaceRegular,
              if (isMobile)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        // showDialog(
                        //   context: context,
                        //   builder: (context) => const RatingDialog(),
                        // );
                      },
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Rate your experience',
                              style: appTextTheme.titleSmall,
                            ),
                          ),
                          horizontalSpaceSmall,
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
                                  index < _currentRating
                                      ? Icons.star
                                      : Icons.star_border,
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
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 16),
                            ),
                            child: Text(
                              'Booking details',
                              style: appTextTheme.labelMedium
                                  ?.copyWith(color: AppColors.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: widget.onBookAgain,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff61007D),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 16),
                            ),
                            child: Text(
                              'Book again',
                              style: appTextTheme.labelMedium
                                  ?.copyWith(color: Colors.white
                                  ,fontSize: 14
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        // showDialog(
                        //   context: context,
                        //   builder: (context) => const RatingDialog(),
                        // );
                      },
                      child: Row(
                        children: [
                          Text(
                            'Rate your experience',
                            style: appTextTheme.titleSmall,
                          ),
                          horizontalSpaceSmall,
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
                                  index < _currentRating
                                      ? Icons.star
                                      : Icons.star_border,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => BookingDetailsWeb()));
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 16),
                            ),
                            child: Text(
                              'Booking details',
                              style: appTextTheme.labelMedium
                                  ?.copyWith(color: AppColors.primary),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: widget.onBookAgain,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff61007D),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 16),
                            ),
                            child: Text(
                              'Book again',
                              style: appTextTheme.labelMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/rating_section_widget.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/select_category_service_sheet.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../model/rating_model.dart';

class PlanBookingCard extends StatefulWidget {
  const PlanBookingCard({required this.planBooking, super.key});
  final UserPackage planBooking;

  @override
  State<PlanBookingCard> createState() => _PlanBookingCardState();
}

class _PlanBookingCardState extends State<PlanBookingCard> {
  @override
  Widget build(BuildContext context) {
    final double displayRating =
        (widget.planBooking.ratings?.rating ?? 0).toDouble();

    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Booking #${widget.planBooking.id}',
                style: appTextTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              Text(
                AppUtils.simpleFormatDate(widget.planBooking.createdAt),
                style: appTextTheme.labelMedium?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
            ],
          ),
          verticalSpaceSmall,
          Text(
            '₹${widget.planBooking.pricingBreakdown?.total}',
            style: appTextTheme.headlineSmall
                ?.copyWith(color: const Color(0XFF6A6A6A)),
          ),
          verticalSpaceSmall,
          const Divider(height: 0, color: Color(0xffCACACA)),
          verticalSpaceSmall,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.planBooking.package?.name ?? 'Package',
                style: appTextTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceSmall,
              Text(
                widget.planBooking.package?.categoryNames?.join(' / ') ?? '',
                style: appTextTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              verticalSpaceRegular,
              // Progress indicator line
              ProgressIndicatorBar(
                primaryTotal: widget.planBooking.primaryTotal!,
                primaryUnit: widget.planBooking.primaryUnit!,
                primaryUsed: widget.planBooking.primaryUsed!,
                secondaryTotal: widget.planBooking.secondaryTotal,
                secondaryUnit: widget.planBooking.secondaryUnit,
                secondaryUsed: widget.planBooking.primaryUsed,
                date: widget.planBooking.expiryAt ?? DateTime.now(),
              ),
              verticalSpaceRegular,
              const Divider(height: 0, color: Color(0xffCACACA)),
              RatingSectionWidget(
                bookingId: widget.planBooking.id ?? 0,
                displayRating: displayRating,
                ratingModel: widget.planBooking.ratings ?? RatingModel(),
                isPackage: true,
              ),
              const Divider(height: 0, color: Color(0xffCACACA)),
              verticalSpaceRegular,
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => PlanDetailsPage(
                                    userPackage: widget.planBooking,
                                  )));
                      // context.router.push(const PlanDetailsRoute());
                    },
                    style: ElevatedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 16.0, horizontal: 16),
                    ),
                    child: Text(
                      'Plan details',
                      style: appTextTheme.headlineSmall
                          ?.copyWith(color: AppColors.primary),
                    ),
                  ),
                  horizontalSpaceRegular,
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16.0, horizontal: 16),
                      ),
                      onPressed: () {
                        final packageType =
                            widget.planBooking.package?.packageType;
                        if (packageType == 'LINKED_TO_SERVICE') {
                        } else if (packageType == 'DIRECT') {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) {
                              return PackageInfoSheet(
                                packageName: widget.planBooking.package?.name ??
                                    'Package',
                                packageType: packageType!,
                              );
                            },
                          );
                        } else {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) {
                              return SelectCategorySheet(
                                categoriesId:
                                    widget.planBooking.package!.categoryIds!,
                                packageBookingId: widget.planBooking.id ?? 0,
                                packageId: widget.planBooking.package?.id ?? 0,
                              );
                            },
                          );
                        }
                      },
                      child: Text(
                        'Book again',
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          )
        ]));
  }
}

class PackageInfoSheet extends StatelessWidget {
  const PackageInfoSheet({
    required this.packageName,
    required this.packageType,
    super.key,
  });

  final String packageName;
  final String packageType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.4,
        minChildSize: 0.4,
        maxChildSize: 0.6,
        snap: true,
        snapSizes: const [0.4, 0.6],
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              PackageInfoDetails(
                packageName: packageName,
                packageType: packageType,
                scrollController: scrollController,
              ),
            ],
          );
        },
      ),
    );
  }
}

class PackageInfoDetails extends StatelessWidget {
  const PackageInfoDetails({
    required this.packageName,
    required this.packageType,
    required this.scrollController,
    super.key,
  });

  final String packageName;
  final String packageType;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    String displayMessage;
    if (packageType == 'LINKED_TO_SERVICE') {
      displayMessage = 'Linked to Service Type Package';
    } else if (packageType == 'DIRECT') {
      displayMessage = 'Direct Type Package';
    } else {
      displayMessage = 'Package Information';
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              packageName,
              style: appTextTheme.titleMedium,
            ),
            verticalSpaceMedium,
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFE0E0E0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    packageType == 'LINKED_TO_SERVICE'
                        ? Icons.link_rounded
                        : Icons.inventory_2_outlined,
                    size: 48,
                    color: AppColors.primary,
                  ),
                  verticalSpaceMedium,
                  Text(
                    displayMessage,
                    style: appTextTheme.titleSmall?.copyWith(
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  verticalSpaceSmall,
                  Text(
                    packageType == 'LINKED_TO_SERVICE'
                        ? 'This package is directly linked to a specific service and can be booked automatically.'
                        : 'This is a direct booking package with predefined configurations.',
                    style: appTextTheme.bodySmall?.copyWith(
                      color: const Color(0xFF6A6A6A),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Got it',
                  style: appTextTheme.titleSmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

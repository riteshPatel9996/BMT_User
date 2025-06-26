import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/rating_section_widget.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/select_category_service_sheet.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/screens/cart_screen.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../model/rating_model.dart';

class PlanBookingCard extends ConsumerStatefulWidget {
  const PlanBookingCard({required this.planBooking, super.key});
  final UserPackage planBooking;

  @override
  ConsumerState<PlanBookingCard> createState() => _PlanBookingCardState();
}

class _PlanBookingCardState extends ConsumerState<PlanBookingCard> {
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);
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
                secondaryUsed: widget.planBooking.secondaryUsed,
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
                      onPressed: () async {
                        final packageType =
                            widget.planBooking.package?.packageType;
                        if (packageType == 'LINKED_TO_SERVICE' ||
                            packageType == 'DIRECT') {
                          final result = await ref
                              .watch(taskRepositoryProvider)
                              .fetchServiceById(
                                  widget.planBooking.package!.serviceId!);
                          result.fold((l) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: ${l.message}')),
                            );
                          }, (service) async {
                            ref.read(taskServiceProvider).addTask(
                                  isMobileDevice,
                                  isMobile,
                                  isTablet,
                                  service,
                                  1, // categoryId
                                  context,
                                  ref,
                                  packageId: widget.planBooking.package!.id,
                                  packageBookingId: widget.planBooking.id,
                                  isPackageServiceBooking: true,
                                );
                          });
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

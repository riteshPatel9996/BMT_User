import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/model/rating_model.dart';
import 'package:bookmytask/feature/profile/model/user_services_booking_detail.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/booking_details_web.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/rating_section_widget.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/screens/cart_screen.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/theme/text_theme.dart';

class BookingCard extends ConsumerWidget {
  final UserServiceBooking booking;
  final bool? isPlanExpiredOrCompleted;

  const BookingCard({
    super.key,
    required this.booking,
    this.isPlanExpiredOrCompleted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final double displayRating = (booking.ratings?.rating ?? 0).toDouble();
    final String formattedStatus =AppUtils.formatStatus(booking.status ??" ");
    final bool isCompleted = booking.status == "completed";
    final ValueNotifier<bool> isLoadingNotifier = ValueNotifier<bool>(false);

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
          isDesktopView
              ? _buildDesktopHeader(context, formattedStatus)
              : _buildMobileHeader(context, formattedStatus),
          verticalSpaceRegular,
          const Divider(height: 0, color: Color(0xffCACACA)),
          verticalSpaceRegular,
          // Display multiple services
          if (booking.services != null && booking.services!.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: booking.services!.asMap().entries.map((entry) {
                  final index = entry.key;
                  final service = entry.value;
                  final category = index < (booking.categories?.length ?? 0) 
                      ? booking.categories![index] 
                      : null;
                  
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: taskInfoCard(
                      isDesktop: isDesktopView,
                      categoryName: category?.name ?? "",
                      serviceName: service.name ?? "",
                      duration: "${service.avgDuration?.toString() ?? '0'} hours",
                    ),
                  );
                }).toList(),
              ),
            ),
          verticalSpaceRegular,
          const Divider(height: 0, color: Color(0xffCACACA)),
          if (!isDesktopView && isCompleted)
            RatingSectionWidget(
              bookingId: booking.id ?? 0,
              displayRating: displayRating,
              ratingModel: RatingModel(), 
            ),
          const Divider(height: 0, color: Color(0xffCACACA)),
          verticalSpaceRegular,
          isDesktopView
              ? _buildDesktopActionButtons(context, isCompleted, displayRating, ref, isLoadingNotifier)
              : _buildMobileActionButtons(context, ref, isLoadingNotifier),
        ],
      ),
    );
  }

  Widget _buildDesktopHeader(BuildContext context, String formattedStatus) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RichText(
          text: TextSpan(
            style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
            children: [
              TextSpan(
                text: "Booking #${booking.id.toString()} ",
              ),
              WidgetSpan(
                child: horizontalSpaceRegular,
              ),
              TextSpan(
                text:
                    "${"Bandra, Mumbai"} | ${AppUtils.simpleFormatDate(booking.createdAt)}",
                style: appTextTheme.labelMedium?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
            ],
          ),
        ),
        _buildStatusAndPrice(formattedStatus),
      ],
    );
  }

  Widget _buildMobileHeader(BuildContext context, String formattedStatus) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Booking #${booking.id.toString()} ",
              style:
                  appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
            ),
            Text(
              AppUtils.simpleFormatDate(booking.createdAt),
              style: appTextTheme.labelMedium?.copyWith(
                color: const Color(0xFF6A6A6A),
              ),
            ),
          ],
        ),
        verticalSpaceRegular,
        _buildStatusAndPrice(formattedStatus),
      ],
    );
  }

  Widget _buildStatusAndPrice(String formattedStatus) {
    return Row(
      children: [
        SvgPicture.asset(
          formattedStatus == 'Cancelled' ? SvgPaths.incomplete : SvgPaths.logo,
          color: formattedStatus == 'Cancelled'
              ? const Color(0xff6A6A6A)
              : Colors.orange,
          height: 16,
          width: 16,
        ),
        horizontalSpaceTiny,
        Text(
          formattedStatus,
          style: appTextTheme.labelMedium?.copyWith(
            color: const Color(0xFF6A6A6A),
          ),
        ),
        horizontalSpaceSmall,
        Text(
          '| ₹ ${booking.pricingBreakdown?.total.toString() ?? ""}',
          style:
              appTextTheme.bodySmall?.copyWith(color: const Color(0xff6A6A6A)),
        ),
      ],
    );
  }

  Widget _buildDesktopActionButtons(
      BuildContext context, bool isCompleted, double displayRating, WidgetRef ref, ValueNotifier<bool> isLoadingNotifier) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        isCompleted
            ? RatingSectionWidget(
                isDeskTop: true,
                bookingId: booking.id ?? 0,
                displayRating: displayRating,
                //                ratingModel: booking.ratings ?? RatingModel(),
                ratingModel: RatingModel(), // Create empty rating model since ratings is now a double
              )
            : const SizedBox.shrink(),
        _buildActionButtons(true, context, ref, isLoadingNotifier),
      ],
    );
  }

  Widget _buildMobileActionButtons(BuildContext context, WidgetRef ref, ValueNotifier<bool> isLoadingNotifier) {
    return _buildActionButtons(false, context, ref, isLoadingNotifier);
  }

  Widget _buildActionButtons(bool isDesktop, BuildContext context, WidgetRef ref, ValueNotifier<bool> isLoadingNotifier) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        OutlinedButton(
          onPressed: () {
            isDesktop
                ? Navigator.push(context,MaterialPageRoute(builder: (context) =>BookingDetailsWeb(bookingId: booking.id!)))
                : context.router
                    .push(BookingDetailsRoute(bookingId: booking.id!));
          },
          style: ElevatedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: EdgeInsets.symmetric(
                horizontal: 16, vertical: isDesktop ? 18 : 16.0),
          ),
          child: Text('Booking details',
              style: appTextTheme.headlineSmall?.copyWith(
                  fontSize: isDesktop ? 18 : 14, color: AppColors.primary)),
        ),
        if (isPlanExpiredOrCompleted != true) ...[
          horizontalSpaceRegular,
          ValueListenableBuilder<bool>(
            valueListenable: isLoadingNotifier,
            builder: (context, isLoading, child) {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                      horizontal: 16, vertical: isDesktop ? 18 : 16.0),
                ),
                onPressed: isLoading ? null : () async {
                  isLoadingNotifier.value = true;
                  
                  if (booking.services != null && booking.services!.isNotEmpty) {
                    final service = booking.services!.first;
                    
                    // Fetch the service to ensure we have the latest data
                    final result = await ref
                        .watch(taskRepositoryProvider)
                        .fetchServiceById(service.id!);
                  
                    result.fold((error) {
                      isLoadingNotifier.value = false;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: ${error.message}')),
                      );
                    }, (service) async {

                      ref.read(taskServiceProvider).addTask(
                        service,
                        booking.categories?.first.id ?? 1,
                        context,
                        ref,
                        packageId: booking.packageId,
                        packageBookingId: booking.packageBookingId,
                        isPackageServiceBooking: booking.packageId != null,
                      );
                      
                      isLoadingNotifier.value = false;
                    });
                  } else {
                    isLoadingNotifier.value = false;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No services available for this booking')),
                    );
                  }
                },
                child: isLoading 
                  ? const SizedBox(
                      height: 15,
                      width: 15,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 1,
                      ),
                    )
                  : Text(
                      'Book again',
                      style: appTextTheme.headlineSmall
                          ?.copyWith(fontSize: isDesktop ? 18 : 14, color: Colors.white),
                    ),
              );
            }
          ),
        ],
      ],
    );
  }

  String _formatStatus(String status) {
    if (status == "pending_payment" || status == "payment_completed" || status =="pay_later") {
      return "Booked";
    }
    if (status.isEmpty) return status;
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  Widget taskInfoCard(
      {required bool isDesktop,
      required String categoryName,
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
          Icon(Icons.electrical_services,
              size: isDesktop ? 40 : 32, color: const Color(0xffDFC9E4)),
          isDesktop ? horizontalSpaceSmall : horizontalSpaceRegular,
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

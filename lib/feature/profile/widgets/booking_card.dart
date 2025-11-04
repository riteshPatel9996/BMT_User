import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/model/rating_model.dart';
import 'package:bookmytask/feature/profile/model/user_services_booking_detail.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/booking_details_web.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/rating_section_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/theme/text_theme.dart';
import '../../cart/repository/cart_repository.dart';
import '../../cart/providers/fetch_cart_provider.dart';
import '../../cart/cart_screen.dart';

class BookingCard extends ConsumerStatefulWidget {
  final UserServiceBooking booking;
  final bool? isPlanExpiredOrCompleted;

  const BookingCard({
    super.key,
    required this.booking,
    this.isPlanExpiredOrCompleted,
  });

  @override
  ConsumerState<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends ConsumerState<BookingCard> {
  @override
  Widget build(
    BuildContext context,
  ) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final double displayRating =
        (widget.booking.ratings?.rating ?? 0).toDouble();
    final String formattedStatus =
        AppUtils.formatStatus(widget.booking.status ?? " ");
    final bool isCompleted = widget.booking.status == "completed";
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
          if (widget.booking.services != null &&
              widget.booking.services!.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: widget.booking.services!.asMap().entries.map((entry) {
                  final index = entry.key;
                  final service = entry.value;
                  final category =
                      index < (widget.booking.categories?.length ?? 0)
                          ? widget.booking.categories![index]
                          : null;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: taskInfoCard(
                      isDesktop: isDesktopView,
                      categoryName: category?.name ?? "",
                      serviceName: service.name ?? "",
                      duration:
                          "${service.avgDuration?.toString() ?? '0'} hours",
                    ),
                  );
                }).toList(),
              ),
            ),
          verticalSpaceRegular,
          const Divider(height: 0, color: Color(0xffCACACA)),
          if (!isDesktopView && isCompleted)
            RatingSectionWidget(
              bookingId: widget.booking.id ?? 0,
              displayRating: displayRating,
              ratingModel: RatingModel(),
            ),
          const Divider(height: 0, color: Color(0xffCACACA)),
          verticalSpaceRegular,
          isDesktopView
              ? _buildDesktopActionButtons(
                  context, isCompleted, displayRating, ref, isLoadingNotifier)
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
                text: "Booking #${widget.booking.id.toString()} ",
              ),
              WidgetSpan(
                child: horizontalSpaceRegular,
              ),
              TextSpan(
                text:
                    "${"Bandra, Mumbai"} | ${AppUtils.simpleFormatDate(widget.booking.createdAt)}",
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
          '| ₹ ${widget.booking.pricingBreakdown?.total.toString() ?? ""}',
          style:
              appTextTheme.bodySmall?.copyWith(color: const Color(0xff6A6A6A)),
        ),
      ],
    );
  }

  Widget _buildDesktopActionButtons(
      BuildContext context,
      bool isCompleted,
      double displayRating,
      WidgetRef ref,
      ValueNotifier<bool> isLoadingNotifier) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        isCompleted
            ? RatingSectionWidget(
                isDeskTop: true,
                bookingId: widget.booking.id ?? 0,
                displayRating: displayRating,
                //                ratingModel: booking.ratings ?? RatingModel(),
                ratingModel:
                    RatingModel(), // Create empty rating model since ratings is now a double
              )
            : const SizedBox.shrink(),
        _buildActionButtons(true, context, ref, isLoadingNotifier),
      ],
    );
  }

  Widget _buildMobileActionButtons(BuildContext context, WidgetRef ref,
      ValueNotifier<bool> isLoadingNotifier) {
    return _buildActionButtons(false, context, ref, isLoadingNotifier);
  }

  Widget _buildActionButtons(bool isDesktop, BuildContext context,
      WidgetRef ref, ValueNotifier<bool> isLoadingNotifier) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        OutlinedButton(
          onPressed: () {
            isDesktop
                ? Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            BookingDetailsWeb(bookingId: widget.booking.id!)))
                : context.router
                    .push(BookingDetailsRoute(bookingId: widget.booking.id!));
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
        if (widget.isPlanExpiredOrCompleted != true) ...[
          horizontalSpaceRegular,
          ValueListenableBuilder<bool>(
              valueListenable: isLoadingNotifier,
              builder: (context, isLoading, child) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                        horizontal: 16, vertical: isDesktop ? 18 : 16.0),
                  ),
                  onPressed: isLoading
                      ? null
                      : () async {
                          isLoadingNotifier.value = true;
                          try {
                            await ref
                                .read(cartRepositoryProvider)
                                .duplicateServiceBooking(
                                  bookingId: widget.booking.id!,
                                );
                            ref.invalidate(fetchCartProvider);
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const CartScreenPage()),
                              );
                            }
                          } finally {
                            if (mounted) {
                              isLoadingNotifier.value = false;
                            } else {
                              isLoadingNotifier.value = false;
                            }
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
                          style: appTextTheme.headlineSmall?.copyWith(
                              fontSize: isDesktop ? 18 : 14,
                              color: Colors.white),
                        ),
                );
              }),
        ],
      ],
    );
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

  // void addServiceToCart(ServiceModel service, BuildContext context) async {
  //   if (service.id == null) return;
  //   try {
  //     // Check if service needs dynamic questionnaire
  //     bool needsDynamicQuestions = (service.pricingType == "QUESTION_BASED" ||
  //         (service.type == "PACKAGE" &&
  //             service.packageSubtype == "LINKED_TO_SERVICE"));
  //
  //     if (needsDynamicQuestions) {
  //       // Show questionnaire with isFromHome: false
  //       ref
  //           .read(cartNotifierProvider.notifier)
  //           .showDynamicQuestionnaireFromCategory(
  //             service: service,
  //             context: context,
  //             packageId: service.type == "PACKAGE" ? service.id : null,
  //           );
  //     } else {
  //       // No questions, add to cart directly
  //       await ref.read(cartNotifierProvider.notifier).addToCart(
  //             service: service,
  //             context: context,
  //             packageId: service.type == "PACKAGE" ? service.id : null,
  //             packageBookingId: null,
  //             isPackageServiceBooking: false,
  //             isFromTaskDetails: false,
  //             isFromHome: false,
  //           );
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Failed to add service: $e')),
  //       );
  //     }
  //   }
  // }
}

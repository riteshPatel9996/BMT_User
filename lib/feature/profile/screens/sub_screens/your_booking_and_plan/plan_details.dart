import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../../task/models/user_package.dart';
import '../../../shimmer/booking_card_shimmer.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/contact_details_widget.dart';

@RoutePage()
class PlanDetailsPage extends ConsumerStatefulWidget {
  const PlanDetailsPage({
    super.key,
    required this.userPackage,
  });
  final UserPackage userPackage;

  @override
  ConsumerState<PlanDetailsPage> createState() => _PlanDetailsPageState();
}

class _PlanDetailsPageState extends ConsumerState<PlanDetailsPage> {
  final ScrollController _scrollController = ScrollController();

  Future<void> _refreshBookings() async {
    await ref.refresh(
        fetchAllServiceBookingProfileProvider(widget.userPackage.packageId)
            .future);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userPackage = widget.userPackage;
    final bookingService =
        ref.watch(fetchAllServiceBookingProfileProvider(widget.userPackage.id));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshBookings,
                color: AppColors.primary,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SymmetricPadding(
                    vertical: 24,
                    horizontal: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: () => Navigator.pop(context),
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 20,
                              ),
                            ),
                            Text(
                              "Booking #${widget.userPackage.id}",
                              style: appTextTheme.titleSmall,
                            ),
                            const Spacer(),
                            Text(
                              "Active",
                              style: appTextTheme.titleSmall?.copyWith(
                                color: const Color(0xFF6A6A6A),
                              ),
                            ),
                          ],
                        ),
                        verticalSpaceMedium,
                        Text(
                          userPackage.package?.name ??
                              "Quarterly maintenance package",
                          style: appTextTheme.bodyMedium
                              ?.copyWith(color: AppColors.primary),
                        ),
                        verticalSpaceRegular,
                        Text(
                          userPackage.package?.categoryNames?.join(' / ') ?? '',
                          style: appTextTheme.displaySmall
                              ?.copyWith(color: const Color(0xff6A6A6A)),
                        ),
                        verticalSpaceMedium,
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 24),
                          decoration: BoxDecoration(
                            color: const Color(0XFFF2F2F2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    (widget.userPackage.pricingBreakdown
                                                ?.total ??
                                            0)
                                        .toString(),
                                    style: appTextTheme.headlineSmall?.copyWith(
                                        color: const Color(0xff6A6A6A)),
                                  ),
                                  Text(
                                    "Valid until ${AppUtils.simpleFormatDateWithYear(userPackage.expiryAt ?? DateTime.now())}",
                                    style: appTextTheme.headlineSmall?.copyWith(
                                        color: const Color(0xff6A6A6A)),
                                  ),
                                ],
                              ),
                              verticalSpaceSmall,
                              ProgressIndicatorBar(
                                  isFromPackageDetail: true,
                                  primaryTotal: userPackage.primaryTotal ?? 0,
                                  primaryUsed: userPackage.primaryUsed ?? 0,
                                  primaryUnit: userPackage.primaryUnit ?? "",
                                  secondaryTotal:
                                      widget.userPackage.secondaryTotal,
                                  secondaryUnit:
                                      widget.userPackage.secondaryUnit,
                                  secondaryUsed:
                                      widget.userPackage.secondaryUsed,
                                  date: userPackage.expiryAt ?? DateTime.now()),
                            ],
                          ),
                        ),
                        verticalSpaceMedium,
                        const ClubCard(),
                        verticalSpaceMedium,
                        bookingService.when(
                            data: (data) {
                              if (data.isEmpty) {
                                return Center(
                                  child: Text(
                                    'No booked services found.',
                                    style: appTextTheme.labelMedium
                                        ?.copyWith(color: AppColors.primary),
                                  ),
                                );
                              }
                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                scrollDirection: Axis.vertical,
                                itemCount: data.length,
                                itemBuilder: (context, index) {
                                  final booking = data[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: BookingCard(
                                      booking: booking,
                                    ),
                                  );
                                },
                              );
                            },
                            error: (er, st) => Text(er.toString()),
                            loading: () => const BookingCardShimmer())
                      ],
                    ),
                  ),
                ),
              ),
            ),
            widget.userPackage.primaryUsed! >=
                        widget.userPackage.primaryTotal! &&
                    (widget.userPackage.secondaryTotal == null ||
                        widget.userPackage.secondaryUsed! >=
                            widget.userPackage.secondaryTotal!)
                ? AppUtils.ContainerActionButton(
                    context: context,
                    text: "Renew now to continue saving",
                    onPressed: () {})
                : const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

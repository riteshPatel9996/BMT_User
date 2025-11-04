import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/provider/fetch_address_provider.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/widgets/cart_widget/service_agrement.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/saved_address_task_widget.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/task_schedule_widget.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/user_details_task_widget.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class BookingConfirmationSection extends ConsumerWidget {
  final bool? showSchedule;
  
  const BookingConfirmationSection({
    super.key,
    this.showSchedule = true,
  });

  Widget _taskInfoCard(BuildContext context, Widget icon, Widget details,
      void Function() onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: Color(0xffE5E5E5),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: icon,
          ),
        ),
        horizontalSpaceSmall,
        SizedBox(
          width: MediaQuery.of(context).size.width * .6,
          child: details,
        ),
        const Spacer(),
        InkWell(
          onTap: onTap,
          child: SvgPicture.asset(SvgPaths.editIcon),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final bookingData = ref.watch(bookingProvider);

    return Column(
      children: [
        verticalSpaceMedium,
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffF2F2F2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              _taskInfoCard(
                context,
                const Icon(
                  size: 20,
                  Icons.person_outline_outlined,
                  color: AppColors.secondary,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking for',
                      style: appTextTheme.titleSmall,
                    ),
                    Text(
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      (bookingData.name?.isNotEmpty == true || bookingData.phoneNumber?.isNotEmpty == true)
                          ? '${bookingData.name ?? 'Your name'} | +91 ${bookingData.phoneNumber ?? 'your number'}'
                          : 'Your name | +91 your number',
                      style: appTextTheme.titleSmall
                          ?.copyWith(color: Colors.black),
                    ),
                  ],
                ),
                () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const UserDetailsModelSheet(),
                  );
                },
              ),
              verticalSpaceSmall,
              const Divider(
                color: AppColors.secondary,
              ),
              verticalSpaceSmall,
              _taskInfoCard(
                context,
                const Icon(
                  Icons.location_on_outlined,
                  size: 20,
                  color: AppColors.secondary,
                ),
                _buildAddressSection(ref),
                () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const SavedAddressModelSheet(),
                  );
                },
              ),
              if (showSchedule == true) ...[
                verticalSpaceSmall,
                const Divider(
                  color: AppColors.secondary,
                ),
                verticalSpaceSmall,
                _taskInfoCard(
                    context,
                    SvgPicture.asset(
                        height: 20, width: 20, SvgPaths.calenderClock),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Task scheduled for',
                            style: appTextTheme.titleSmall),
                        Text(
                          maxLines: 2,
                          overflow: TextOverflow.clip,
                          bookingData.taskSchedule != null
                              ? AppUtils.formatScheduleDateTime(
                                  bookingData.taskSchedule!)
                              : 'Choose a date to schedule',
                          style: appTextTheme.titleSmall
                              ?.copyWith(color: Colors.black),
                        ),
                      ],
                    ), () {
                  // showModalBottomSheet(
                  //     context: context,
                  //     isScrollControlled: true,
                  //     backgroundColor: Colors.transparent,
                  //     builder: (context) => const TaskScheduleModelSheet());

                  if (isDesktopView || isTablet) {
                    showDialog(
                      context: context,
                      builder: (context) => const TaskScheduleModelSheet()
                    );
                  } else {
                    showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => const TaskScheduleModelSheet());
                  }
                }),
              ],
            ],
          ),
        ),

      ],
    );
  }

  Widget _buildAddressSection(WidgetRef ref) {
    final bookingData = ref.watch(bookingProvider);
    final addressDetails =
        AppUtils.formatAddress(bookingData.address ?? AddressModel());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Address', style: appTextTheme.titleSmall),
        Text(
          bookingData.address?.addressName ??
              'Please add an address for service',
          style: appTextTheme.titleSmall?.copyWith(color: Colors.black),
        ),
        Text(
          maxLines: 4,
          overflow: TextOverflow.clip,
          addressDetails,
          style: appTextTheme.bodySmall?.copyWith(color: const Color.fromARGB(255, 112, 109, 109)),
        ),
      ],
    );
  }
}

//                      Text((service?.finalPrice ?? 0).toStringAsFixed(2)),

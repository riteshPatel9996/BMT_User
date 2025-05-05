import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/widgets/bmt_asuurance_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/app_utiles.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../../user/model/address_model.dart';
import '../../../widgets/contact_details_widget.dart';

@RoutePage()
class BookingDetailsPage extends ConsumerStatefulWidget {
  const BookingDetailsPage({required this.bookingId, super.key});
  final int bookingId;

  @override
  ConsumerState<BookingDetailsPage> createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends ConsumerState<BookingDetailsPage> {
  bool _isExpanded = false;

  Widget bmtAssuranceInfoRow({
    required IconData leadingIcon,
    required String leadingText,
    required IconData trailingIcon,
    required String trailingText,
  }) {
    return Row(
      children: [
        Icon(leadingIcon, color: const Color(0xFFFFBB00), size: 20),
        horizontalSpaceSmall,
        Text(
          leadingText,
          style: appTextTheme.displaySmall?.copyWith(color: Colors.black),
        ),
        const Spacer(),
        Icon(trailingIcon, color: const Color(0xFFFFBB00), size: 20),
        horizontalSpaceSmall,
        Text(trailingText,
            style: appTextTheme.displaySmall?.copyWith(color: Colors.black)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingConfirmDetails =
        ref.watch(bookingConfirmedProvider(widget.bookingId ?? 0));
    return Scaffold(
      body: SafeArea(
        child: bookingConfirmDetails.when(
          data: (data) {
            return SingleChildScrollView(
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
                          "Booking #${data.id}",
                          style: appTextTheme.titleSmall,
                        ),
                        const Spacer(),
                        Text(
                          "Booked",
                          style: appTextTheme.titleSmall?.copyWith(
                            color: const Color(0xFF6A6A6A),
                          ),
                        ),
                      ],
                    ),
                    verticalSpaceMedium,
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0XFFF2F2F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Task details",
                                style: appTextTheme.bodyMedium
                                    ?.copyWith(color: AppColors.primary),
                              ),
                              Text(
                                "Booking ID #${data.id.toString()}",
                                style: appTextTheme.headlineSmall
                                    ?.copyWith(color: AppColors.secondary),
                              )
                            ],
                          ),
                          verticalSpaceMedium,
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.electrical_services_rounded,
                                color: Color(0xffD9D9D9),
                              ),
                              horizontalSpaceSmall,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Text(
                                  //   data.service?.name ??
                                  //       'Electrical Service',
                                  //   style: appTextTheme.titleSmall
                                  //       ?.copyWith(
                                  //       color: AppColors.primary,
                                  //       fontSize: 18),
                                  // ),
                                  // verticalSpaceTiny,
                                  Row(
                                    children: [
                                      Text(
                                        data.service?.type ??
                                            'Inspection visit',
                                        style: appTextTheme.headlineSmall
                                            ?.copyWith(
                                          color: const Color(0xFF6A6A6A),
                                        ),
                                      ),
                                      Text(
                                        ' | ',
                                        style: appTextTheme.headlineSmall
                                            ?.copyWith(
                                          color: const Color(0xFF6A6A6A),
                                        ),
                                      ),
                                      Text(
                                        '${data.service?.duration ?? 1} hour',
                                        style: appTextTheme.headlineSmall
                                            ?.copyWith(
                                          color: const Color(0xFF6A6A6A),
                                        ),
                                      ),
                                    ],
                                  ),
                                  verticalSpaceTiny,
                                  InkWell(
                                    onTap: () {
                                      // showModalBottomSheet(
                                      //   context: context,
                                      //   isScrollControlled: true,
                                      //   backgroundColor:
                                      //       Colors.transparent,
                                      //   builder: (context) =>
                                      //       AddTaskModelSheet(
                                      //     isYourTaskList: true,
                                      //     service: service,
                                      //   ),
                                      // );
                                    },
                                    child: Row(
                                      children: [
                                        Text(
                                          'Edit Add-ons',
                                          style:
                                              appTextTheme.titleSmall?.copyWith(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        horizontalSpaceTiny,
                                        const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                          color: AppColors.primary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              // const Spacer(),
                              // Text(
                              //   '₹${data.service?.price?.toInt() ?? 0}',
                              //   style: appTextTheme.headlineSmall
                              //       ?.copyWith(
                              //           color: AppColors.secondary,
                              //           fontSize: 18),
                              // ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    verticalSpaceMedium,
                    const ClubCard(),
                    verticalSpaceMedium,
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0XFFF2F2F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          bookingInfoCard(
                              context,
                              Icons.person_outline_outlined,
                              "Contact details",
                              "${data.name} | ${data.phone}"),
                          verticalSpaceSmall,
                          const Divider(),
                          verticalSpaceSmall,
                          bookingInfoCard(
                              context,
                              Icons.location_on_outlined,
                              "Address",
                              "${data.address?.addressName} \n${AppUtils.formatAddress(data.address ?? AddressModel())}"),
                          verticalSpaceSmall,
                          const Divider(),
                          verticalSpaceSmall,
                          bookingInfoCard(
                              context,
                              Icons.calendar_today_outlined,
                              "Task scheduled for",
                              AppUtils.formatScheduleDateTime(
                                  data.scheduleSlot?.toUtc().toLocal() ??
                                      DateTime.now()),
                              editOntap: true,
                              addNote: false),
                          verticalSpaceSmall,
                          const Divider(),
                          verticalSpaceSmall,
                          bookingInfoCard(context, Icons.edit_outlined,
                              "Note for the task man", data.note ?? "N/A",
                              editOntap: true, addNote: true)
                        ],
                      ),
                    ),
                    verticalSpaceMedium,
                    const BmTaskAssuranceCard(),
                    verticalSpaceMedium,
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0XFFF2F2F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Payment details",
                            style: appTextTheme.bodyMedium
                                ?.copyWith(color: AppColors.primary),
                          ),
                          verticalSpaceRegular,
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xff61007D),
                                    Color(0xffB000E3),
                                  ]),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: FittedBox(
                                child: SvgPicture.asset(
                                    SvgPaths.youSaved300)),
                          ),
                          verticalSpaceSmall,
                          Row(
                            children: [
                              SvgPicture.asset(SvgPaths.pay),
                              horizontalSpaceSmall,
                              Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Payment mode",
                                    style: appTextTheme.titleSmall
                                        ?.copyWith(
                                        color: Colors.black,
                                        fontSize: 14),
                                  ),
                                  verticalSpaceSmall,
                                  Text(
                                    "Amazon pay wallet | ₹${data.pricingBreakdown.toPay}",
                                    style: appTextTheme.headlineSmall
                                        ?.copyWith(
                                      color: const Color(0xff6A6A6A),
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                          const Divider(),
                          if (_isExpanded)
                            Column(
                              children: [
                                verticalSpaceRegular,
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Total of all tasks',
                                      style: appTextTheme.bodySmall
                                          ?.copyWith(
                                        color: Colors.black,
                                      ),
                                    ),
                                    Text(
                                      '₹ ${data.pricingBreakdown.subtotal?.toStringAsFixed(0)}',
                                      style: appTextTheme.bodySmall
                                          ?.copyWith(
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                                verticalSpaceSmall,
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Taxes',
                                      style: appTextTheme.bodySmall
                                          ?.copyWith(
                                        color: Colors.black,
                                      ),
                                    ),
                                    Text(
                                      '₹ ${data.pricingBreakdown.taxes?.toStringAsFixed(0)}',
                                      style: appTextTheme.bodySmall
                                          ?.copyWith(
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                                verticalSpaceSmall,
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('BMT Club discount',
                                        style: appTextTheme.titleSmall),
                                    Text(
                                        '- ₹ ${data.pricingBreakdown.discountTotal?.toStringAsFixed(0)}',
                                        style: appTextTheme.titleSmall),
                                  ],
                                ),
                                verticalSpaceSmall,
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('BMT Wallet Balance',
                                        style: appTextTheme.titleSmall),
                                    Text(
                                        '- ₹ ${data.pricingBreakdown.walletDeduction?.toStringAsFixed(0)}',
                                        style: appTextTheme.titleSmall),
                                  ],
                                ),
                                verticalSpaceSmall,
                                const Divider(
                                  color: AppColors.secondary,
                                ),
                              ],
                            ),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  "Grand total",
                                  style: appTextTheme.titleSmall
                                      ?.copyWith(color: Colors.black),
                                ),
                                const Spacer(),
                                Text(
                                  "₹ ${data.pricingBreakdown.toPay}",
                                  style: appTextTheme.titleSmall
                                      ?.copyWith(color: Colors.black),
                                ),
                                horizontalSpaceTiny,
                                InkWell(
                                    onTap: () {},
                                    child: const Icon(
                                      Icons.keyboard_arrow_down_sharp,
                                      color: AppColors.secondary,
                                    ))
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                    verticalSpaceMedium,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cancellation & reschedule policy',
                          style: appTextTheme.titleSmall
                              ?.copyWith(color: const Color(0xff6A6A6A)),
                        ),
                        verticalSpaceRegular,
                        Text(
                          "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: const Color(0xFF6A6A6A),
                          ),
                        ),
                        verticalSpaceRegular,
                        TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                          ),
                          child: Text(
                            'Learn more',
                            style: appTextTheme.headlineSmall?.copyWith(
                                color: const Color(0xFF6A6A6A),
                                decoration: TextDecoration.underline),
                          ),
                        ),
                        verticalSpaceMedium,
                        OutlinedButton(
                          onPressed: () {
                            CancellationBottomSheet(context: context).show();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Cancel booking',
                            style: appTextTheme.displaySmall?.copyWith(
                              color: const Color(0xffD70015),
                            ),
                          ),
                        ),
                      ],
                    ),
                    verticalSpaceMedium,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Need any help?',
                          style: appTextTheme.bodyMedium?.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        verticalSpaceRegular,
                        const SupportButtonsWidget()
                      ],
                    ),
                    verticalSpaceLarge,
                  ],
                ),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            return Center(
              child: Text('Error: ${error.toString()}'),
            );
          },
        ),
      ),
    );
  }

  Widget bookingInfoCard(
    BuildContext context,
    IconData icon,
    String title,
    String body, {
    bool? editOntap,
    bool addNote = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppColors.secondary,
        ),
        horizontalSpaceSmall,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: appTextTheme.bodyMedium
                  ?.copyWith(color: Colors.black, fontSize: 14),
            ),
            verticalSpaceSmall,
            Text(
              body,
              style: appTextTheme.headlineSmall
                  ?.copyWith(color: AppColors.secondary, fontSize: 16),
            ),
            if (editOntap == true) ...[
              verticalSpaceSmall,
              InkWell(
                onTap: () {
                  // Your tap logic
                },
                child: Row(
                  children: [
                    Text(
                      addNote ? "Add note" : "Reschedule task",
                      style: appTextTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        fontSize: 14,
                      ),
                    ),
                    horizontalSpaceTiny,
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.primary,
                      size: 15,
                    ),
                  ],
                ),
              ),
            ]
          ],
        )
      ],
    );
  }
}

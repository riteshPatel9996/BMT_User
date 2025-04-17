import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/screens/your_task_list.dart';
import 'package:bookmytask/feature/task/widgets/bmt_asuurance_card.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BookingConfirmedScreen extends ConsumerStatefulWidget {
  const BookingConfirmedScreen({this.bookingId, super.key});
  final int? bookingId;

  @override
  ConsumerState<BookingConfirmedScreen> createState() =>
      _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState
    extends ConsumerState<BookingConfirmedScreen> {
  @override
  Widget build(BuildContext context) {
    final bookingConfirmDetails =
        ref.watch(bookingConfirmedProvider(widget.bookingId ?? 0));
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              Expanded(
                child: SingleChildScrollView(
                    child: bookingConfirmDetails.when(
                        data: (details) {
                          return SymmetricPadding(
                            vertical: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  InkWell(
                                      onTap: () {
                                        context.router.push(const HomeRoute());
                                      },
                                      child: const Icon(
                                          Icons.keyboard_arrow_left)),
                                  Text(
                                    "Booking Confirmed!",
                                    style: appTextTheme.titleSmall,
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.person_outline_outlined)
                                ]),
                                verticalSpaceMedium,
                                Container(
                                  width: double.infinity,
                                  height:
                                      MediaQuery.of(context).size.height * .2,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      image: const DecorationImage(
                                          image: AssetImage(
                                              AppPaths.appRunningPic),
                                          fit: BoxFit.cover)),
                                ),
                                verticalSpaceMedium,
                                Row(
                                  children: [
                                    SvgPicture.asset(
                                      SvgPaths.logo,
                                      color: Color(0xffFF9800),
                                      height: 64,
                                      width: 64,
                                    ),
                                    horizontalSpaceSmall,
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Woohoo!",
                                          style: appTextTheme.titleLarge,
                                        ),
                                        Text(
                                          "Your space just got a happiness upgrade!",
                                          style: appTextTheme.headlineSmall
                                              ?.copyWith(
                                                  color: AppColors.secondary),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                                verticalSpaceMedium,
                                const Divider(
                                  color: AppColors.secondary,
                                ),
                                verticalSpaceMedium,
                                Text(
                                  "What’s next?",
                                  style: appTextTheme.titleMedium,
                                ),
                                verticalSpaceMedium,
                                const ServiceTimelineCard(),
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Task details",
                                            style: appTextTheme.bodyMedium
                                                ?.copyWith(
                                                    color: AppColors.primary),
                                          ),
                                          Text(
                                            "Booking ID #${details.id.toString()}",
                                            style: appTextTheme.headlineSmall
                                                ?.copyWith(
                                                    color: AppColors.secondary),
                                          )
                                        ],
                                      ),
                                      verticalSpaceMedium,
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Icon(
                                            Icons.electrical_services_rounded,
                                            color: Color(0xffD9D9D9),
                                          ),
                                          horizontalSpaceSmall,
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                details.service?.name ??
                                                    'Electrical Service',
                                                style: appTextTheme.titleSmall
                                                    ?.copyWith(
                                                        color:
                                                            AppColors.primary,
                                                        fontSize: 18),
                                              ),
                                              verticalSpaceTiny,
                                              Row(
                                                children: [
                                                  Text(
                                                    details.service?.type ??
                                                        'Inspection visit',
                                                    style: appTextTheme
                                                        .headlineSmall
                                                        ?.copyWith(
                                                      color: const Color(
                                                          0xFF6A6A6A),
                                                    ),
                                                  ),
                                                  Text(
                                                    ' | ',
                                                    style: appTextTheme
                                                        .headlineSmall
                                                        ?.copyWith(
                                                      color: const Color(
                                                          0xFF6A6A6A),
                                                    ),
                                                  ),
                                                  Text(
                                                    '${details.service?.duration ?? 1} hour',
                                                    style: appTextTheme
                                                        .headlineSmall
                                                        ?.copyWith(
                                                      color: const Color(
                                                          0xFF6A6A6A),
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
                                                      style: appTextTheme
                                                          .titleSmall
                                                          ?.copyWith(
                                                        color:
                                                            AppColors.primary,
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
                                          //   '₹${details.service?.price?.toInt() ?? 250}',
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
                                // const WhatsNextSection(),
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
                                          "${details.name} | ${details.phone}"),
                                      verticalSpaceSmall,
                                      Divider(),
                                      verticalSpaceSmall,
                                      bookingInfoCard(
                                          context,
                                          Icons.location_on_outlined,
                                          "Address",
                                          AppUtils.formatAddress(
                                              details.address ??
                                                  AddressModel())),
                                      verticalSpaceSmall,
                                      Divider(),
                                      verticalSpaceSmall,
                                      bookingInfoCard(
                                          context,
                                          Icons.calendar_today_outlined,
                                          "Task scheduled for",
                                          AppUtils.formatScheduleDateTime(
                                              details.scheduleSlot
                                                      ?.toUtc()
                                                      .toLocal() ??
                                                  DateTime.now())),
                                      verticalSpaceSmall,
                                      Divider(),
                                      verticalSpaceSmall,
                                      bookingInfoCard(
                                        context,
                                        Icons.edit_outlined,
                                        "Note for the task man",
                                        details.note ?? "N/A",
                                      )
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Payment details",
                                        style: appTextTheme.bodyMedium
                                            ?.copyWith(
                                                color: AppColors.primary),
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
                                          borderRadius:
                                              BorderRadius.circular(5),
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
                                                "Amazon pay wallet | ₹${details.subTotal}",
                                                style: appTextTheme
                                                    .headlineSmall
                                                    ?.copyWith(
                                                  color:
                                                      const Color(0xff6A6A6A),
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                      Divider(),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Grand total",
                                            style: appTextTheme.titleSmall
                                                ?.copyWith(color: Colors.black),
                                          ),
                                          Spacer(),
                                          Text(
                                            "₹ ${details.subTotal}",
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
                                      )
                                    ],
                                  ),
                                ),
                                verticalSpaceMedium,
                                const CancellationPolicyWidget(),
                                Text(
                                  "Need any help?",
                                  style: appTextTheme.bodyMedium
                                      ?.copyWith(color: AppColors.primary),
                                ),
                                verticalSpaceRegular,
                                const SupportButtonsWidget(),
                                verticalSpaceLarge
                              ],
                            ),
                          );
                        },
                        error: (er, st) => Text(er.toString()),
                        loading: () => const CircularProgressIndicator())),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SymmetricPadding(
                  vertical: 16,
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {},
                      child: Text('Proceed',
                          style: appTextTheme.bodyMedium
                              ?.copyWith(color: Colors.white)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget bookingInfoCard(
      BuildContext context, IconData icon, String title, String body) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: const Color(0xffCACACA),
        ),
        horizontalSpaceSmall,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: appTextTheme.bodyMedium
                  ?.copyWith(color: Colors.black, fontSize: 12),
            ),
            verticalSpaceSmall,
            Text(
              body,
              style: appTextTheme.headlineSmall
                  ?.copyWith(color: AppColors.secondary),
            )
          ],
        )
      ],
    );
  }
}





//dummy write now
class ServiceTimelineCard extends StatelessWidget {
  const ServiceTimelineCard({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> steps = [
      {
        'icon': Icons.whatshot,
        'title': 'Booking confirmation',
        'description': 'sent via whatsapp',
      },
      {
        'icon': Icons.headset_mic,
        'title': 'Reminder call',
        'description': '3 hours prior to the scheduled booking',
      },
      {
        'icon': Icons.sentiment_satisfied_alt,
        'title': 'Follow up',
        'description': 'post task completion to ensure 100% satisfaction',
      }
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFFF2F2F2),
                  child: Icon(
                    step['icon'],
                    color: AppColors.primary, // Purple color
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 16,
                    color: Colors.grey.withOpacity(0.3),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step['title'],
                      style: appTextTheme.headlineSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                          fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(step['description'],
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: AppColors.secondary,
                      )),
                  if (!isLast) const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

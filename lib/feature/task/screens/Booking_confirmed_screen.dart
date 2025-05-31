import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
import 'package:bookmytask/feature/service/web_widgets/bmt_assurance.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/screens/your_task_list.dart';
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
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bookingConfirmDetails =
        ref.watch(bookingConfirmedProvider(widget.bookingId ?? 0));
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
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
                                child: const Icon(Icons.keyboard_arrow_left)),
                            Text(
                              "Booking Confirmed!",
                              style: appTextTheme.titleSmall,
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: (){
                                final currentRoute = context.router.current.name;
                                if (currentRoute != ProfileRoute.name) {
                                  context.router.replaceAll([const ProfileRoute()]);
                                }
                              },
                              child: const Icon(
                                Icons.person_outline_outlined,
                                color: AppColors.secondary,
                              ),
                            )
                          ]),
                          verticalSpaceMedium,
                          Container(
                            width: double.infinity,
                            height: MediaQuery.of(context).size.height * .2,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                image: const DecorationImage(
                                    image: AssetImage(AppPaths.appRunningPic),
                                    fit: BoxFit.cover)),
                          ),
                          verticalSpaceMedium,
                          Row(
                            children: [
                              SvgPicture.asset(
                                SvgPaths.logo,
                                color: const Color(0xffFF9800),
                                height: 45,
                                width: 45,
                              ),
                              horizontalSpaceSmall,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Woohoo!",
                                    style: appTextTheme.titleLarge,
                                  ),
                                  Text(
                                    "Your space just got a happiness upgrade!",
                                    style: appTextTheme.headlineSmall
                                        ?.copyWith(color: AppColors.secondary),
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
                                          ?.copyWith(color: AppColors.primary),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                                  color: AppColors.primary,
                                                  fontSize: 18),
                                        ),
                                        verticalSpaceTiny,
                                        Row(
                                          children: [
                                            Text(
                                              details.service?.type ??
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
                                              '${details.service?.finalPrice ?? 1} hour',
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
                                                style: appTextTheme.titleSmall
                                                    ?.copyWith(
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
                                    const Spacer(),
                                    Text(
                                      '₹${details.service?.price?.toInt() ?? 250}',
                                      style: appTextTheme.headlineSmall
                                          ?.copyWith(
                                              color: AppColors.secondary,
                                              fontSize: 18),
                                    ),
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
                                    const Icon(
                                      Icons.person_outline_outlined,
                                      color: Color(0xffCACACA),
                                    ),
                                    "Contact details",
                                    "${details.name} | ${details.phone}"),
                                verticalSpaceSmall,
                                const Divider(),
                                verticalSpaceSmall,
                                bookingInfoCard(
                                    context,
                                    const Icon(
                                      Icons.location_on_outlined,
                                      color: Color(0xffCACACA),
                                    ),
                                    "Address",
                                    "${details.address?.addressName} \n${AppUtils.formatAddress(details.address ?? AddressModel())}"),
                                verticalSpaceSmall,
                                const Divider(),
                                verticalSpaceSmall,
                                bookingInfoCard(
                                    context,
                                    SvgPicture.asset(SvgPaths.calenderClock,
                                        width: 20,
                                        height: 20,
                                        color: const Color(0xffCACACA)),
                                    "Task scheduled for",
                                    AppUtils.formatScheduleDateTime(details
                                            .scheduleSlot
                                            ?.toUtc()
                                            .toLocal() ??
                                        DateTime.now())),
                                verticalSpaceSmall,
                                Divider(),
                                verticalSpaceSmall,
                                bookingInfoCard(
                                  context,
                                  SvgPicture.asset(
                                    SvgPaths.editIcon,
                                    width: 20,
                                    height: 20,
                                    color: const Color(0xffCACACA),
                                  ),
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
                                    child: Text(
                                      "You saved ₹${details.pricingBreakdown.discountTotal?.toStringAsFixed(0)} with BMT club! ",
                                      style: appTextTheme.titleSmall?.copyWith(
                                        fontSize: 15,
                                        decorationColor:
                                            const Color(0xFFF8AF3C),
                                        foreground: Paint()
                                          ..shader = const LinearGradient(
                                            colors: [
                                              Color(0xFFFFEA75),
                                              Color(0xFFFEE66C),
                                              Color(0xFFFDD84E), // #FDD84E
                                              Color(0xFFF8AF3C), // #F8AF3C
                                              Color(0xFFBD7611), // #BD7611
                                            ],
                                            stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                                          ).createShader(
                                            const Rect.fromLTWH(
                                                0.0, 0.0, 230.0, 50.0),
                                          ),
                                      ),
                                    )),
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
                                          "Amazon pay wallet | ₹${details.pricingBreakdown.total}",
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
                                            '₹ ${details.pricingBreakdown.subtotal?.toStringAsFixed(0)}',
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
                                            '₹ ${details.pricingBreakdown.taxes?.toStringAsFixed(0)}',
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
                                              '- ₹ ${details.pricingBreakdown.discountTotal?.toStringAsFixed(0)}',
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
                                              details.pricingBreakdown
                                                              .walletDeduction !=
                                                          null &&
                                                      details.pricingBreakdown
                                                              .walletDeduction! >
                                                          0
                                                  ? '- ₹ ${details.pricingBreakdown.walletDeduction!.toStringAsFixed(0)}'
                                                  : '₹ ${details.pricingBreakdown.walletDeduction?.toStringAsFixed(0) ?? '0'}',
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
                                        "₹ ${details.pricingBreakdown.total}",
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
                  loading: () =>
                      const Center(child: CircularProgressIndicator()))),
        ),
      ),
    );
  }

  Widget bookingInfoCard(
      BuildContext context, Widget widget, String title, String body) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        widget,
        horizontalSpaceSmall,
        Expanded(
          child: Column(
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
                  maxLines: 3,
                  style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary, fontSize: 16),
              )
            ],
          ),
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
        'svgIcon': SvgPaths.whatsapp,
        'title': 'Booking confirmation',
        'description': 'sent via whatsapp',
      },
      {
        'svgIcon': SvgPaths.supportAgent,
        'title': 'Reminder call',
        'description': '3 hours prior to the scheduled booking',
      },
      {
        'svgIcon': SvgPaths.smileIcon,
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
                  backgroundColor: const Color(0xFFF2F2F2),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SvgPicture.asset(
                      step['svgIcon'],
                      width: 20,
                      height: 20,
                      color: AppColors.primary, // Purple color
                    ),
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

import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/widgets/cancellation_policy_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../profile/widgets/contact_details_widget.dart';
import '../../service/web_widgets/bmt_assurance.dart';
import 'Booking_confirmed_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PackageServicesListPage extends StatelessWidget {
  const PackageServicesListPage(
      {required this.service, required this.packageBookingId, super.key});
  final ServiceModel service;
  final int packageBookingId;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
            child: SingleChildScrollView(
                child: SymmetricPadding(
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Task details",
                          style: appTextTheme.bodyMedium
                              ?.copyWith(color: AppColors.primary),
                        ),
                        Text(
                          "Booking ID #${packageBookingId.toString()}",
                          style: appTextTheme.headlineSmall
                              ?.copyWith(color: AppColors.secondary),
                        )
                      ],
                    ),
                    verticalSpaceMedium,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                service.name ?? 'Electrical Service',
                                maxLines: 2,
                                style: appTextTheme.titleSmall?.copyWith(
                                    color: AppColors.primary, fontSize: kIsWeb ? 18 : 18.sp,
                                ),
                              ),
                            ),
                            Text(
                              '₹${service.price?.toInt() ?? 250}',
                              style: appTextTheme.headlineSmall?.copyWith(
                                  color: AppColors.secondary, fontSize: kIsWeb ? 18 : 18.sp),
                            ),
                          ],
                        ),
                        verticalSpaceTiny,
                        Text(
                          service.categories?.join(" / ") ?? 'Inspection visit',
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: const Color(0xFF6A6A6A),
                          ),
                        ),
                      ],
                    ),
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
                          "You saved ₹${((service.price ?? 0) - (service.finalPrice ?? 0)).toStringAsFixed(0)} with BMT club!",
                          style: appTextTheme.titleSmall?.copyWith(
                            fontSize: kIsWeb ? 15 : 15.sp,
                            decorationColor: const Color(0xFFF8AF3C),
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
                                const Rect.fromLTWH(0.0, 0.0, 230.0, 50.0),
                              ),
                          ),
                        )),
                    verticalSpaceSmall,
                    Row(
                      children: [
                        SvgPicture.asset(SvgPaths.pay),
                        horizontalSpaceSmall,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Payment mode",
                              style: appTextTheme.titleSmall
                                  ?.copyWith(color: Colors.black, fontSize: kIsWeb ? 14 : 14.sp),
                            ),
                            verticalSpaceSmall,
                            Text(
                              "Amazon pay wallet | ₹${service.finalPrice}",
                              style: appTextTheme.headlineSmall?.copyWith(
                                color: const Color(0xff6A6A6A),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "Grand total",
                          style: appTextTheme.titleSmall
                              ?.copyWith(color: Colors.black),
                        ),
                        const Spacer(),
                        Text(
                          "₹ ${service.finalPrice}",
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
                style:
                    appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
              ),
              verticalSpaceRegular,
              const SupportButtonsWidget(),
              verticalSpaceLarge
            ],
          ),
        ))),
      ),
    );
  }
}

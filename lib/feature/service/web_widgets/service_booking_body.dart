import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/dotted_line_painter_widget.dart';
import '../../home/widgets/task_card.dart';
import '../../task/screens/your_task_list.dart';
import 'billing_section_web_widget.dart';

class ServiceBookingBody extends StatefulWidget {
  const ServiceBookingBody({super.key});

  @override
  State<ServiceBookingBody> createState() => _ServiceBookingBodyState();
}

class _ServiceBookingBodyState extends State<ServiceBookingBody> {
  bool agreeToProvide = true;
  bool pledgeDignity = true;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile
            ? 16
            : isTablet
                ? 32
                : 121,
      ),
      child: Column(
        children: [
          isTablet ? _buildMobileLayout() : _buildDesktopLayout(isMobile),
          verticalSpaceLarge,
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return const Column(
      children: [],
    );
  }

  Widget _buildDesktopLayout(bool isMobile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        verticalStepTracker(),
        horizontalSpaceRegular,
        Expanded(child: serviceUserInfo(isMobile)),
        horizontalSpaceMedium,
        Expanded(child: serviceBookingInfo(isMobile)),
      ],
    );
  }

  Widget verticalStepTracker() {
    List<bool> steps = [true, true, true, false];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32.0),
      child: Column(
        children: List.generate(steps.length, (index) {
          bool isActive = steps[index];
          bool isLast = index == steps.length - 1;

          Color lineColor = const Color(0xff6A6A6A);
          if (!isLast) {
            lineColor =
                steps[index + 1] ? const Color(0xffFF9800) : Colors.grey;
          }

          return Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xffFF9800)
                      : const Color(0xffEBEBEB),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(
                      left: 7, top: 8, bottom: 8, right: 5),
                  child: SvgPicture.asset(
                    SvgPaths.logo,
                    color: Colors.white,
                    height: 20,
                    width: 20,
                  ),
                ),
              ),
              if (!isLast)
                SizedBox(
                  height: 64,
                  child: CustomPaint(
                    painter: DottedLinePainter(color: lineColor),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget serviceBookingInfo(bool isMobile) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0XFFF2F2F2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              TaskDetailsSection(

                service: ServiceModel(), categoryId: 2,

              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: ClubCardTask(),
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
        InkWell(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xffF2F2F2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 11, vertical: 11),
                    decoration: const BoxDecoration(
                      color: Color(0xffD9D9D9),
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(
                      SvgPaths.editIcon,
                      width: 18,
                      height: 18,
                      color: AppColors.secondary,
                    )),
                horizontalSpaceSmall,
                Text(
                  "Add a note for the Service Executive",
                  style: appTextTheme.titleSmall
                      ?.copyWith(fontSize: 18, color: AppColors.secondary),
                ),
              ],
            ),
          ),
        ),
        verticalSpaceMedium,
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0XFFF2F2F2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Tasks often booked together",
                style: appTextTheme.bodyMedium
                    ?.copyWith(fontSize: 24, color: AppColors.primary),
              ),
              verticalSpaceMedium,
              SizedBox(
                height: 220,
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  itemCount: 10,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(right: isMobile ? 16.0 : 8),
                      child: SizedBox(
                        width: 160,
                        child: TaskCard(
                          isMobile: isMobile ? true : false,
                          addIcon: true,
                          isDiscounted: false,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffF2F2F2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xffE5E5E5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.percent,
                  size: 21,
                  color: AppColors.secondary,
                ),
              ),
              horizontalSpaceSmall,
              Text(
                "Apply coupons & offers",
                style: appTextTheme.titleSmall
                    ?.copyWith(fontSize: 18, color: AppColors.secondary),
              ),
              const Spacer(),
              Text(
                "1 offer",
                style: appTextTheme.titleSmall,
              ),
              const Icon(
                Icons.keyboard_arrow_right,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
        const BillingSectionWeb(),
      ],
    );
  }

  Widget serviceUserInfo(bool isMobile) {
    return Column(
      children: [
        _taskInfoCard(
            context: context,
            icon: Icons.person_outline_outlined,
            title: "Booking for",
            subTitle: "Abhishek Chaturvedi | +91 93819 73928",
            onTap: () {}),
        verticalSpaceRegular,
        _taskInfoCard(
            context: context,
            icon: Icons.location_on_outlined,
            title: "Address",
            subTitle: "Home",
            description:
                "Shop No B101, Samartha Aishwarya, Andheri West, Mumbai 400 053.",
            onTap: () {}),
        verticalSpaceRegular,
        _taskInfoCard(
            context: context,
            icon: Icons.calendar_today_outlined,
            title: "Task scheduled for",
            subTitle: "2:00 PM  |  Wed, July 24",
            onTap: () {}),
        verticalSpaceRegular,
        _taskInfoCard(
          context: context,
          icon: Icons.account_balance_wallet_rounded,
          isPay: true,
          widget: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  colors: [Color(0xff61007D), Color(0xffB000E3)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )),
            child: Center(
                child: Text(
              "Pay ₹384",
              style: appTextTheme.labelMedium?.copyWith(color: Colors.white),
            )),
          ),
        ),
        verticalSpaceMediumLarge,
        const ServiceAgreementList(),
        verticalSpaceMedium,
        const CancellationPolicyWidget(),
      ],
    );
  }

  Widget _taskInfoCard({
    required BuildContext context,
    required IconData icon,
    String? title,
    String? subTitle,
    String? description,
    void Function()? onTap,
    Widget? widget,
    bool isPay = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xffE5E5E5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 32,
              color: AppColors.secondary,
            ),
          ),
          horizontalSpaceSmall,
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                isPay
                    ? Flexible(child: (widget ?? const SizedBox()))
                    : Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (title != null)
                              Text(
                                title,
                                style: appTextTheme.titleSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (subTitle != null) ...[
                              verticalSpaceSmall,
                              Text(
                                subTitle,
                                style: appTextTheme.bodyMedium
                                    ?.copyWith(color: Colors.black),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ],
                            if (description != null)
                              Text(
                                description,
                                style: appTextTheme.headlineSmall
                                    ?.copyWith(color: AppColors.secondary),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 3,
                              ),
                          ],
                        ),
                      ),
                isPay
                    ? const SizedBox.shrink()
                    : InkWell(
                        onTap: onTap,
                        child: SvgPicture.asset(
                          SvgPaths.editIcon,
                          height: 18,
                          width: 18,
                        ))
              ],
            ),
          ),
        ],
      ),
    );
  }
}

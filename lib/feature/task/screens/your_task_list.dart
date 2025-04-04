import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../../home/widgets/task_card.dart';
import '../widgets/add_task.dart';
import '../widgets/billing_section_widget.dart';

class YourTaskList extends StatelessWidget {
  const YourTaskList({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: SymmetricPadding(
                  vertical: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: const Icon(
                                Icons.arrow_back_ios,
                                size: 20,
                              )),
                          horizontalSpaceTiny,
                          Text(
                            "Your task list",
                            style: appTextTheme.titleSmall,
                          ),
                          const Spacer(),
                          const Icon(Icons.person_outline_outlined)
                        ],
                      ),
                      verticalSpaceRegular,
                      const TaskDetailsSection(),
                      verticalSpaceRegular,
                      const ClubCardTask(),
                      verticalSpaceRegular,
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xffF2F2F2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: const BoxDecoration(
                                color: Color(0xffD9D9D9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit_outlined,
                                color: AppColors.secondary,
                              ),
                            ),
                            horizontalSpaceSmall,
                            Text(
                              "Add a note for the Service Executive",
                              style: appTextTheme.titleSmall
                                  ?.copyWith(color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ),
                      verticalSpaceRegular,
                      Text(
                        "Tasks often booked together",
                        style: appTextTheme.bodyMedium
                            ?.copyWith(fontSize: 20, color: AppColors.primary),
                      ),
                      verticalSpaceRegular,
                      SizedBox(
                        height: 230,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: 10,
                          itemBuilder: (context, index) {
                            return const Padding(
                              padding: EdgeInsets.only(right: 16.0),
                              child: SizedBox(
                                width: 160,
                                child: TaskCard(
                                  isDiscounted: false,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      verticalSpaceRegular,
                      const BookingConfirmationSection(),
                      verticalSpaceRegular,
                      const Divider(
                        color: AppColors.secondary,
                      ),
                      verticalSpaceRegular,
                      const CancellationPolicyWidget(),
                      verticalSpaceRegular,
                      const BillingSection(),
                      verticalSpaceLarge
                    ],
                  ),
                ),
              ),
            ),
            Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8.0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(SvgPaths.visaColor),
                    horizontalSpaceSmall,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text("Pay ₹320 using",style:appTextTheme.headlineSmall?.copyWith(fontSize: 16,color: Colors.black) ,),
                      Row(
                        children: [
                          Text("DBS Debit",style:appTextTheme.displaySmall?.copyWith(fontSize:14,color: AppColors.secondary) ),
                          const Icon(Icons.keyboard_arrow_up,)
                        ],
                      ),
                        Text("**** 3448",style:appTextTheme.displaySmall?.copyWith(fontSize: 14,color: AppColors.secondary) )
                      ],
                    ),
                    const Spacer(),
                    ElevatedButton(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) =>  AddTaskModelSheet(isYourTaskList: true,),
                          );
                          },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40.0),
                          child: Text(
                            "Book task",
                            style: appTextTheme.bodyMedium,
                          ),
                        )),
                  ],
                ))
          ],
        ),
      ),
    );
  }
}

class TaskDetailsSection extends StatelessWidget {
  const TaskDetailsSection({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                  Text(
                    'Electrical Service',
                    style: appTextTheme.titleSmall
                        ?.copyWith(color: AppColors.primary, fontSize: 18),
                  ),
                  verticalSpaceTiny,
                  Row(
                    children: [
                      Text(
                        'Inspection visit',
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF6A6A6A),
                        ),
                      ),
                      Text(
                        ' | ',
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF6A6A6A),
                        ),
                      ),
                      Text(
                        '1 hour',
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF6A6A6A),
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceTiny,
                  Row(
                    children: [
                      Text(
                        'Edit Add-ons',
                        style: appTextTheme.titleSmall?.copyWith(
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
                ],
              ),
              const Spacer(),
              Text(
                '₹250',
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary, fontSize: 18),
              ),
              horizontalSpaceSmall,
              const Icon(
                Icons.delete_outline,
                size: 20,
                color: Color(0xffD9D9D9),
              ),
            ],
          ),
          verticalSpaceRegular,
          Text(
            "Please note: Your booking includes 1 hour of service. If the task requires more time, our taskman will inform you in advance, and you can settle any additional charges at that point.",
            style: appTextTheme.headlineSmall
                ?.copyWith(color: AppColors.secondary),
          )
        ],
      ),
    );
  }
}

class CancellationPolicyWidget extends StatelessWidget {
  const CancellationPolicyWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cancellation & reschedule policy',
          style:
              appTextTheme.titleSmall?.copyWith(color: const Color(0xff6A6A6A)),
        ),
        verticalSpaceRegular,
        Text(
          "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
          style: appTextTheme.headlineSmall?.copyWith(
            color: const Color(0xFF6A6A6A),
          ),
        ),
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
      ],
    );
  }
}

class ClubCardTask extends StatelessWidget {
  const ClubCardTask({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff61007D),
            Color(0xffB000E3),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SvgPicture.asset(
                SvgPaths.bookMyTaskClubGroupIcon,
              ),
              Column(
                children: [
                  Text(
                    "Saved ₹ 120 with",
                    style:
                        appTextTheme.bodyMedium?.copyWith(color: Colors.white),
                  ),
                  verticalSpaceTiny,
                  Text(
                    "Club Membership",
                    style: appTextTheme.bodyMedium?.copyWith(
                      decoration: TextDecoration.underline,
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
                          const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                        ),
                    ),
                  )
                ],
              )
            ],
          ),
          verticalSpaceRegular,
          const Divider(
            thickness: 2,
            color: Colors.white,
          ),
          verticalSpaceRegular,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Added for ₹50 for 3 months",
                style: appTextTheme.bodyMedium
                    ?.copyWith(color: Colors.white, fontSize: 14),
              ),
              Container(
                decoration: BoxDecoration(
                    color: Colors.purpleAccent.withOpacity(.4),
                    border: Border.all(color: Colors.white),
                    borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
                  child: Text(
                    "Remove",
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: Colors.white),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}

class BookingConfirmationSection extends StatelessWidget {
  const BookingConfirmationSection({super.key});

  Widget _taskInfoCard(Widget icon, Widget details) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: const BoxDecoration(
            color: Color(0xffD9D9D9),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: icon,
          ),
        ),
        horizontalSpaceSmall,
        Expanded(child: details),
        const Spacer(),
        const Icon(
          Icons.edit_outlined,
          color: AppColors.secondary,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffF2F2F2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: const BoxDecoration(
                  color: Color(0xffD9D9D9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.percent,
                  color: AppColors.secondary,
                ),
              ),
              horizontalSpaceSmall,
              Text(
                "Apply coupons & offers",
                style: appTextTheme.titleSmall
                    ?.copyWith(color: AppColors.secondary),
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
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffF2F2F2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              _taskInfoCard(
                  const Icon(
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
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        'Abhishek | +91 93819 73928',
                        style: appTextTheme.titleSmall
                            ?.copyWith(color: Colors.black),
                      ),
                    ],
                  )),
              verticalSpaceSmall,
              const Divider(
                color: AppColors.secondary,
              ),
              verticalSpaceSmall,
              _taskInfoCard(
                const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.secondary,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Address',
                      style: appTextTheme.titleSmall,
                    ),
                    Text(
                      'Home',
                      style: appTextTheme.titleSmall
                          ?.copyWith(color: Colors.black),
                    ),
                    Text(
                      maxLines: 2,
                      overflow: TextOverflow.clip,
                      'Shop No B101, Samartha Aishwarya,Andheri West, Mumbai 400 053.',
                      style: appTextTheme.bodySmall
                          ?.copyWith(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
              verticalSpaceSmall,
              const Divider(
                color: AppColors.secondary,
              ),
              verticalSpaceSmall,
              _taskInfoCard(
                const Icon(
                  Icons.edit_calendar_outlined,
                  color: AppColors.secondary,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Task scheduled for', style: appTextTheme.titleSmall),
                    Text(
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      '2:00 PM | Wed, July 24',
                      style: appTextTheme.titleSmall
                          ?.copyWith(color: Colors.black),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
        Row(
          children: [
            SvgPicture.asset(
              SvgPaths.logo,
              height: 24,
              width: 24,
              color: AppColors.primary,
            ),
            horizontalSpaceSmall,
            Expanded(
                child: Text(
                    'I agree to provide a ladder and treat the service professional with respect.',
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: AppColors.secondary))),
          ],
        ),
        verticalSpaceSmall,
        Row(
          children: [
            SvgPicture.asset(
              SvgPaths.logo,
              height: 24,
              width: 24,
              color: AppColors.primary,
            ),
            horizontalSpaceSmall,
            Text('I solemnly ',
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary)),
            Text("pledge to uphold dignity.",
                style: appTextTheme.headlineSmall?.copyWith(
                    color: AppColors.secondary,
                    decoration: TextDecoration.underline))
          ],
        ),
      ],
    );
  }
}

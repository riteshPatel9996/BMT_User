import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../auth/screens/otp_verification_page.dart';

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Task details',
                style: appTextTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              Text(
                'Booking ID #24554',
                style: appTextTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
            ],
          ),
          verticalSpaceRegular,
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
                  Text('Electrical Service', style: appTextTheme.titleSmall),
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
                  verticalSpaceSmall,
                  Row(
                    children: [
                      Text(
                        'Edit Add-ons',
                        style: appTextTheme.titleSmall?.copyWith(
                            color: AppColors.primary, fontSize: 16),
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
                style: appTextTheme.headlineSmall?.copyWith(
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


class ClubCard extends StatelessWidget {
  const ClubCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("BookMyTask",
              style: appTextTheme.titleMedium?.copyWith(
                foreground: Paint()
                  ..style = PaintingStyle.fill
                  ..shader = const LinearGradient(
                    colors: [
                      Color(0xFFFFEA75),
                      Color(0xFFFEE66C),
                      Color(0xFFFDD84E),
                      Color(0xFFF8AF3C),
                      Color(0xFFBD7611),
                    ],
                    stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                  ).createShader(
                    const Rect.fromLTWH(0.0, 10.0, 120.0, 150.0),
                  ),
                fontWeight: FontWeight.w600,
              )),
          Container(
            width: 125,
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFFEA75),
                    Color(0xFFF8AF3C),
                  ],
                )),
            child: Padding(
              padding: const EdgeInsets.only(left: 4.0),
              child: Text(
                "C L U B",
                style: appTextTheme.titleMedium?.copyWith(fontSize: 15),
              ),
            ),
          ),
          verticalSpaceRegular,
          Text(
            "Welcome to the club!\nEnjoy 32+ exclusive benefits, all yours to enjoy",
            style: appTextTheme.bodyMedium?.copyWith(color: Colors.white, fontSize: 14),
          ),
          verticalSpaceRegular,
          const OtpInput(),
          verticalSpaceRegular,
          Row(
            children: [
              Text(
                "Explore benefits",
                style: appTextTheme.bodyMedium?.copyWith(color: Colors.white, fontSize: 16),
              ),
              horizontalSpaceTiny,
              const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.white)
            ],
          ),
        ],
      ),
    );
  }
}




class ContactDetailsSection extends StatelessWidget {
  const ContactDetailsSection({super.key});

  Widget _buildDetailRow(
      String title,
      String subtitle, {
        IconData? icon,
        bool showDivider = true,
        bool reschedule = false,
        bool addNote = false,
      }) {
    return Column(
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: const Color(0xFF6A6A6A)),
              horizontalSpaceSmall,
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: appTextTheme.titleSmall?.copyWith(color: Colors.black),
                  ),
                  verticalSpaceTiny,
                  Text(
                    subtitle,
                    style: appTextTheme.bodySmall?.copyWith(
                      color: const Color(0xFF6A6A6A),
                    ),
                  ),
                  verticalSpaceSmall,
                  reschedule
                      ? Row(
                    children: [
                      Text(
                        addNote ? "Add note" : "Reschedule task",
                        style: appTextTheme.titleSmall?.copyWith(
                            color: AppColors.primary, fontSize: 14),
                      ),
                      horizontalSpaceTiny,
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: AppColors.primary, size: 15)
                    ],
                  )
                      : const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
        if (showDivider) ...[
          verticalSpaceRegular,
          const Divider(color: Color(0xFFCACACA)),
          verticalSpaceRegular,
        ],
      ],
    );
  }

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
          _buildDetailRow(
            "Contact details",
            "Abhishek | +91 93819 73928",
            icon: Icons.person_outline,
          ),
          _buildDetailRow(
            "Address",
            "Home\nShop No B101, Samartha Aishwarya, Andheri West, Mumbai 400 053.",
            icon: Icons.location_on_outlined,
          ),
          _buildDetailRow(
            "Task scheduled for",
            "2:00 PM  |  Wed, July 24",
            icon: Icons.calendar_today_outlined,
            reschedule: true,
          ),
          _buildDetailRow(
            "Note for the task man",
            "2:00 PM  |  Wed, July 24",
            icon: Icons.edit_outlined,
            reschedule: true,
            addNote: true,
            showDivider: false,
          ),
        ],
      ),
    );
  }
}


class BmtAssuranceWidget extends StatelessWidget {

  const BmtAssuranceWidget({super.key});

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
          Text(
            'Payment details',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceRegular,
          Container(
            decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(5)),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text("You saved ₹300 with BMT Club!",
                  style: appTextTheme.titleSmall?.copyWith(
                    foreground: Paint()
                      ..style = PaintingStyle.fill
                      ..shader = const LinearGradient(
                        colors: [
                          Color(0xFFFFEA75),
                          Color(0xFFFEE66C),
                          Color(0xFFFDD84E),
                          Color(0xFFF8AF3C),
                          Color(0xFFBD7611),
                        ],
                        stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                      ).createShader(
                        const Rect.fromLTWH(
                            0.0, 120.0, 160.0, 200.0),
                      ),
                    fontWeight: FontWeight.w600,
                  )),
            ),
          ),
          verticalSpaceRegular,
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
                        ?.copyWith(color: Colors.black,fontSize: 14),
                  ),
                  verticalSpaceSmall,
                  Text(
                    "Amazon pay wallet | ₹213.23",
                    style: appTextTheme.headlineSmall?.copyWith(
                      color: const Color(0xff6A6A6A),
                    ),
                  ),
                ],
              )
            ],
          ),
          verticalSpaceRegular,
          const Divider(
            color: Color(0xff6A6A6A),
          ),
          verticalSpaceRegular,
          Row(
            children: [
              Text("Grand total",style: appTextTheme.titleSmall?.copyWith(color: Colors.black),),
              Spacer(),
              Text("₹ 500",style: appTextTheme.bodySmall?.copyWith(color: Colors.black)),
              horizontalSpaceTiny,
              const Icon(Icons.keyboard_arrow_down_rounded,size: 20,)
            ],
          )
        ],
      ),
    );
  }
}


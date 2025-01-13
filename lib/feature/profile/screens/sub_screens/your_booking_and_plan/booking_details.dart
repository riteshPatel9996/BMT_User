import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/contact_details_widget.dart';
import 'package:flutter/cupertino.dart';

class BookingDetailsPage extends StatefulWidget {
  const BookingDetailsPage({super.key});

  @override
  State<BookingDetailsPage> createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends State<BookingDetailsPage> {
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
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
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
                      "Booking #21938",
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
                const TaskDetailsSection(),
                verticalSpaceMedium,
                const ClubCard(),
                verticalSpaceMedium,
                const ContactDetailsSection(),
                verticalSpaceMedium,
                Text('BMT assurance', style: appTextTheme.titleMedium),
                verticalSpaceRegular,
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bmtAssuranceInfoRow(
                          leadingIcon: Icons.calendar_today_outlined,
                          leadingText: '30 days service warranty*',
                          trailingIcon: Icons.currency_rupee,
                          trailingText: 'Transparent pricing'),
                      verticalSpaceRegular,
                      bmtAssuranceInfoRow(
                          leadingIcon: Icons.lock_outline,
                          leadingText: 'Secure booking process',
                          trailingIcon: Icons.star_border,
                          trailingText: '100% task satisfaction'),
                      verticalSpaceRegular,
                      bmtAssuranceInfoRow(
                          leadingIcon: Icons.security_outlined,
                          leadingText: 'Task insurance*',
                          trailingIcon: Icons.verified_user_outlined,
                          trailingText: 'Verified by Securitas'),
                    ],
                  ),
                ),
                verticalSpaceMedium,
                const BmtAssuranceWidget(),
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
                      onPressed: (){
                        CancellationBottomSheet(context:context ).show();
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
        ),
      ),
    );
  }
}

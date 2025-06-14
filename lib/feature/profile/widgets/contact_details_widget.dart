import 'package:bookmytask/feature/profile/widgets/verify_modal_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../../auth/screens/otp_verification_page.dart';

class ClubCard extends StatelessWidget {
  const ClubCard({super.key});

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
          SvgPicture.asset(
            SvgPaths.bookMyTaskClubGroupIcon,
          ),
          verticalSpaceRegular,
          Text(
            "Welcome to the club!\nEnjoy 32+ exclusive benefits, all yours to enjoy",
            style: appTextTheme.bodyMedium
                ?.copyWith(color: Colors.white, fontSize: 14),
          ),
          verticalSpaceRegular,
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: List.generate(8, (index) {
            return Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white),
                  borderRadius: BorderRadius.circular(8),
                  image: const DecorationImage(
                    image: AssetImage(AppPaths.livingHome), // dynamic image list
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
          verticalSpaceRegular,
          Row(
            children: [
              Text(
                "Explore benefits",
                style: appTextTheme.bodyMedium
                    ?.copyWith(color: Colors.white, fontSize: 16,decoration: TextDecoration.underline),
              ),
              horizontalSpaceTiny,
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 12, color: Colors.white)
            ],
          ),
        ],
      ),
    );
  }
}

class BmtAssuranceWidget extends StatelessWidget {
   BmtAssuranceWidget({this.isWeb=false ,super.key});
  bool? isWeb;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:isWeb==true ? Colors.white : const Color(0XFFF2F2F2),
        border: Border.all(width: 1,color:isWeb==true ? Color(0xff6A6A6A):const Color(0XFFF2F2F2),),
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
                        const Rect.fromLTWH(0.0, 120.0, 160.0, 200.0),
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
                        ?.copyWith(color: Colors.black, fontSize: 14),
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
              Text(
                "Grand total",
                style: appTextTheme.titleSmall?.copyWith(color: Colors.black),
              ),
              Spacer(),
              Text("₹ 500",
                  style: appTextTheme.bodySmall?.copyWith(color: Colors.black)),
              horizontalSpaceTiny,
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
              )
            ],
          )
        ],
      ),
    );
  }
}

class CancellationBottomSheet {
  final BuildContext context;

  CancellationBottomSheet({
    required this.context,
  });

  void show() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SymmetricPadding(
          vertical: 24,
          horizontal: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Why?🥺',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMedium,
              Text(
                'You can reschedule this booking as well.',
                style: appTextTheme.titleSmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceRegular,
              Text(
                "However, if you prefer to cancel, you can.\nNo worries, there won't be any charge.'",
                style: appTextTheme.titleSmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMedium,
              Text(
                'Our cancellation policy:',
                style: appTextTheme.titleSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              Text(
                "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
                style: appTextTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              verticalSpaceRegular,
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    barrierColor: Colors.black54,
                    builder: (context) => const CancellationPolicyDialog(),
                  );
                },
                child: Text(
                  'Learn more',
                  style: appTextTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF6A6A6A),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        CancelBottomSheet(context: context).show();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Cancel booking',
                        style: appTextTheme.displaySmall?.copyWith(
                            color: const Color(0xffD70015), fontSize: 16),
                      ),
                    ),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        RescheduleBottomSheet(context: context)
                            .rescheduleBottom();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6A1B9A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Reschedule',
                        style: appTextTheme.displaySmall
                            ?.copyWith(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class RescheduleBottomSheet {
  final BuildContext context;

  RescheduleBottomSheet({
    required this.context,
  });

  void cancellationPolicy() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SymmetricPadding(
          child: Column(
            children: [
              Text(
                "Our cancellation policy",
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              )
            ],
          ),
        );
      },
    );
  }

  void rescheduleBottom() {
    int selectedDateIndex = 0;
    int selectedTimeIndex = -1;
    final now = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SymmetricPadding(
              vertical: 24,
              horizontal: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select your preferred date',
                    style: appTextTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  verticalSpaceMedium,
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(
                        5,
                        (index) {
                          final date = now.add(Duration(days: index));
                          final isSelected = index == selectedDateIndex;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  selectedDateIndex = index;
                                });
                              },
                              child: Container(
                                width: 64,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : const Color(0xFFF2F2F2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      '${date.day}',
                                      style: appTextTheme.titleSmall?.copyWith(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.black54,
                                      ),
                                    ),
                                    Text(
                                      _getDayName(date.weekday),
                                      style:
                                          appTextTheme.headlineSmall?.copyWith(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  verticalSpaceMedium,
                  Text(
                    'Select task start time',
                    style: appTextTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  verticalSpaceMedium,
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 2,
                    ),
                    itemCount: 16, // 4 rows of time slots
                    itemBuilder: (context, index) {
                      final isSelected = index == selectedTimeIndex;
                      return InkWell(
                        onTap: () {
                          setState(() {
                            selectedTimeIndex = index;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : const Color(0xFFE0E0E0),
                            ),
                            color: isSelected
                                ? AppColors.primary.withOpacity(0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Text(
                              '01:30 PM',
                              style: appTextTheme.headlineSmall?.copyWith(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  verticalSpaceMedium,
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Proceed',
                        style: appTextTheme.displaySmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }
}

class CancelBottomSheet {
  final BuildContext context;

  CancelBottomSheet({
    required this.context,
  });

  void show() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SymmetricPadding(
          vertical: 24,
          horizontal: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Why?🥺',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceRegular,
              Text(
                'Our cancellation policy:',
                style: appTextTheme.titleSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              Text(
                "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
                style: appTextTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              verticalSpaceRegular,
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    barrierColor: Colors.black54,
                    builder: (context) => const CancellationPolicyDialog(),
                  );
                },
                child: Text(
                  'Learn more',
                  style: appTextTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF6A6A6A),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              verticalSpaceRegular,
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    VerifyModalSheet.show(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Cancel booking',
                    style: appTextTheme.headlineSmall?.copyWith(
                      color: Colors.red,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SupportButtonsWidget extends StatelessWidget {
  const SupportButtonsWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0XFFFF9800),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16.0),
            ),
            onPressed: () {
              // Add chat button functionality here
            },
            child: Text(
              'Chat with us now',
              style: appTextTheme.headlineSmall?.copyWith(color: Colors.white),
            ),
          ),
        ),
        verticalSpaceSmall,
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0XFFF2F2F2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16.0),
            ),
            onPressed: () {
              // Add WhatsApp support functionality here
            },
            child: Text(
              'Whatsapp our support',
              style: appTextTheme.headlineSmall
                  ?.copyWith(color: const Color(0xff6A6A6A)),
            ),
          ),
        ),
        verticalSpaceSmall,
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0XFFF2F2F2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16.0),
            ),
            onPressed: () {
              // Add call button functionality here
            },
            child: Text(
              'Call us at 1800 3000 5149',
              style: appTextTheme.headlineSmall
                  ?.copyWith(color: const Color(0xff6A6A6A)),
            ),
          ),
        ),
      ],
    );
  }
}

class PlanDetailsSection extends StatelessWidget {
   PlanDetailsSection({required this.service ,required this.price,super.key});
  final String service;
  final String price;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: kIsWeb ? null :const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: kIsWeb ? Colors.white: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                kIsWeb ?service ?? "Electrical / Plumbing / Gardening / Carpentry" : price ?? "₹1100",
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: Color(0xff6A6A6A)),
              ),
              Text(
                "Valid until 04 Jan 2024",
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: Color(0xff6A6A6A)),
              ),
            ],
          ),
          verticalSpaceSmall,
          Row(
            children: List.generate(
              8,
              (index) => Flexible(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: index == 8 - 1 ? 0 : 4),
                  decoration: BoxDecoration(
                    color:
                        index < 2 ? AppColors.primary : const Color(0xFFDFC9E4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          verticalSpaceSmall,
          Text(
            "You’ve used 2 hours of service",
            style: appTextTheme.labelMedium?.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}


class CancellationPolicyDialog extends StatefulWidget {
  const CancellationPolicyDialog({
    super.key,
  });

  @override
  State<CancellationPolicyDialog> createState() => _CancellationPolicyDialogState();
}

class _CancellationPolicyDialogState extends State<CancellationPolicyDialog> {
  late DraggableScrollableController _dragController;

  @override
  void initState() {
    super.initState();
    _dragController = DraggableScrollableController();
  }

  @override
  void dispose() {
    _dragController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.72,
        maxChildSize: 0.75,
        snap: false,
        snapSizes: const [0.72, 0.75],
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              CancellationPolicyDialogDetails(
                scrollController: scrollController,
                dragController: _dragController,
              ),
            ],
          );
        },
      ),
    );
  }
}

class CancellationPolicyDialogDetails extends StatelessWidget {
  final ScrollController scrollController;
  final DraggableScrollableController dragController;

  const CancellationPolicyDialogDetails({
    super.key,
    required this.scrollController,
    required this.dragController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          verticalSpaceMedium,
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Our cancellation policy',
                    style: appTextTheme.titleLarge?.copyWith(fontSize: 24),
                  ),
                  verticalSpaceMedium,
                  Text(
                    'We understand in some cases you may need to cancel or reschedule a Scheduled Task, please refer our Terms of Service for details of the Cancellation and Rescheduling Policy.',
                    style: appTextTheme.displaySmall?.copyWith(color: Colors.black),
                  ),
                  
         verticalSpaceRegular,
                  
                  // Policy Table
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.thirdColor, width: 1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            // Header row
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                              decoration: const BoxDecoration(
                            
                                border: Border(
                                  bottom: BorderSide(color: AppColors.thirdColor, width: 1),
                                ),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Cancel or Reschedule Task',
                                      style: appTextTheme.displaySmall?.copyWith(fontWeight: FontWeight.w500,color: AppColors.secondary),
                                    ),
                                  ),
                                  Text(
                                    'Charges',
                                    style: appTextTheme.displaySmall?.copyWith(fontWeight: FontWeight.w500,color: AppColors.secondary),
                                  ),
                                ],
                              ),
                            ),
                            
                            // Policy rows
                            _buildPolicyRow(
                              '3 Hours prior to the scheduled time',
                              'Free',
                              showBorder: true,
                            ),
                            _buildPolicyRow(
                              'Taskman not assigned',
                              'Free',
                              showBorder: true,
                            ),
                            _buildPolicyRow(
                              'Within 3 Hours to the scheduled time',
                              'Upto INR 150',
                              showBorder: false,
                            ),
                          ],
                        ),
                      ),
                      // Single continuous vertical line between columns
                      Positioned(
                        top: 1,
                        bottom: 1,
                        right: MediaQuery.of(context).size.width * 0.25, // Adjust this value to position between columns
                        child: Container(
                          width: 1,
                          color: AppColors.thirdColor,
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceRegular,
                  // Refunds Section
                  Text(
                    'Refunds',
                    style: appTextTheme.displaySmall?.copyWith(color: AppColors.secondary, fontWeight: FontWeight.w500),
                  ),
                   Text(
                    'A refund request shall be processed within 10 working days, after completion of verification and confirmation of approval of the refund as per our Refund Policy.',
                    style: appTextTheme.displaySmall?.copyWith(color: AppColors.secondary),
                  ),
                  verticalSpaceRegular,
                  // Warranty Section
                  Text(
                    'Warranty',
                      style: appTextTheme.displaySmall?.copyWith(color: AppColors.secondary, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    'All services undertaken by BookMyTask which are covered in the Warranty Policy will carry a warranty period as may be specified by BookMyTask for the Services offered. Warranty is restricted to the labour service only and any materials or consumables used in the warranty will be chargeable.',
                    style: appTextTheme.displaySmall?.copyWith(color: AppColors.secondary),
                  ),
                  verticalSpaceRegular,
                ],
              ),
            ),
          ),
          
    SymmetricPadding.horizontal(
      child: ElevatedButton(
        onPressed: (){
          Navigator.pop(context);
        },
        child: Text(
          'Got it!',
          style: appTextTheme.bodyMedium,
        ),
      ),
    ) 
        ],
      ),
    );
  }
  
  Widget _buildPolicyRow(String condition, String charge, {required bool showBorder}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:showBorder == false ? BorderRadius.circular(12) : null,
        border: showBorder 
          ? const Border(bottom: BorderSide(color: AppColors.thirdColor, width: 1))
          : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              condition,
              style: appTextTheme.displaySmall?.copyWith(color: AppColors.secondary),
            ),
          ),
          Text(
            charge,
            style: appTextTheme.displaySmall?.copyWith(color: AppColors.secondary),
          ),
        ],
      ),
    );
  }
}

// Usage example:
// To show the dialog:

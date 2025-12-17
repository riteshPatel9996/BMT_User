import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/widgets/symmetric_padding.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CancellationPolicySheet extends StatefulWidget {
  const CancellationPolicySheet({
    super.key,
  });

  @override
  State<CancellationPolicySheet> createState() =>
      _CancellationPolicySheetState();
}

class _CancellationPolicySheetState extends State<CancellationPolicySheet> {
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
                    style: appTextTheme.titleLarge?.copyWith(fontSize: kIsWeb ? 24 : 24.sp),
                  ),
                  verticalSpaceMedium,
                  Text(
                    'We understand in some cases you may need to cancel or reschedule a Scheduled Task, please refer our Terms of Service for details of the Cancellation and Rescheduling Policy.',
                    style: appTextTheme.displaySmall
                        ?.copyWith(color: Colors.black),
                  ),

                  verticalSpaceRegular,

                  // Policy Table
                  policyTable(),
                  verticalSpaceRegular,
                  // Refunds Section
                  Text(
                    'Refunds',
                    style: appTextTheme.displaySmall?.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w500),
                  ),
                  Text(
                    'A refund request shall be processed within 10 working days, after completion of verification and confirmation of approval of the refund as per our Refund Policy.',
                    style: appTextTheme.displaySmall
                        ?.copyWith(color: AppColors.secondary),
                  ),
                  verticalSpaceRegular,
                  // Warranty Section
                  Text(
                    'Warranty',
                    style: appTextTheme.displaySmall?.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w500),
                  ),
                  Text(
                    'All services undertaken by BookMyTask which are covered in the Warranty Policy will carry a warranty period as may be specified by BookMyTask for the Services offered. Warranty is restricted to the labour service only and any materials or consumables used in the warranty will be chargeable.',
                    style: appTextTheme.displaySmall
                        ?.copyWith(color: AppColors.secondary),
                  ),
                  verticalSpaceRegular,
                ],
              ),
            ),
          ),
          SymmetricPadding.horizontal(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'Got it!',
                style: appTextTheme.bodyMedium,
              ),
            ),
          ),
          verticalSpaceRegular,
        ],
      ),
    );
  }

  Widget policyTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffCACACA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildTableRow('Cancel or Reschedule Task', 'Charges',
              isHeader: true),
          _buildTableRow('3 Hours prior to the scheduled time', 'Free'),
          _buildTableRow('Taskman not assigned', 'Free'),
          _buildTableRow(
              'Within 3 Hours to the scheduled time', 'Upto INR 150'),
        ],
      ),
    );
  }

  Widget _buildTableRow(String left, String right, {bool isHeader = false}) {
    return Row(
      children: [
        Expanded(
          flex: 7,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xffCACACA)),
                right: BorderSide(color: Color(0xffCACACA)),
              ),
            ),
            child: Text(
              left,
              style: TextStyle(
                fontSize: isHeader ? 16 : 14,
                fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal,
                color: const Color(0xff666666),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xffE0E0E0)),
              ),
            ),
            child: Text(
              right,
              style: TextStyle(
                fontSize: isHeader ? 16 : 14,
                fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal,
                color: const Color(0xff666666),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPolicyRow(String condition, String charge,
      {required bool showBorder}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: showBorder == false ? BorderRadius.circular(12) : null,
        border: showBorder
            ? const Border(
                bottom: BorderSide(color: AppColors.thirdColor, width: 1))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              condition,
              style: appTextTheme.displaySmall
                  ?.copyWith(color: AppColors.secondary),
            ),
          ),
          Text(
            charge,
            style:
                appTextTheme.displaySmall?.copyWith(color: AppColors.secondary),
          ),
        ],
      ),
    );
  }
}

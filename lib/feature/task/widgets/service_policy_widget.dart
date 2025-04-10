import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ServicePolicyWidget extends StatelessWidget {
  const ServicePolicyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Service Policies',
              style:
                  appTextTheme.titleMedium?.copyWith(color: AppColors.primary)),
          verticalSpaceSmall,
          Text(
            'We understand in some cases you may need to cancle or reschedule a Scheduled Task, please refer our Terms of Service for details of the Cancellation and Rescheduling Policy.',
            style: appTextTheme.displaySmall?.copyWith(
                fontSize: kIsWeb ? 16 : 14, color: AppColors.secondary),
          ),
          kIsWeb ? verticalSpaceMediumLarge : verticalSpaceRegular,
          kIsWeb
              ? LayoutBuilder(
                  builder: (context, constraints) {
                    return constraints.maxWidth > 600
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 1,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildRefundsSection(),
                                    verticalSpaceRegular,
                                    _buildWarrantySection(),
                                  ],
                                ),
                              ),
                              horizontalSpaceRegular,
                              Expanded(
                                flex: 1,
                                child: policyTable(),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              policyTable(),
                              verticalSpaceRegular,
                              _buildRefundsSection(),
                              verticalSpaceRegular,
                              _buildWarrantySection(),
                            ],
                          );
                  },
                )
              : Column(
                  children: [
                    policyTable(),
                    verticalSpaceRegular,
                    _buildRefundsSection(),
                    verticalSpaceRegular,
                    _buildWarrantySection(),
                  ],
                )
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

  Widget _buildRefundsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Refunds',
            style: appTextTheme.titleSmall
                ?.copyWith(fontSize: 16, color: AppColors.secondary)),
        verticalSpaceTiny,
        Text(
            'A refund request shall be processed within 10 working days, after completion of verification and confirmation of approval of the refund as per our Refund Policy.',
            style: appTextTheme.displaySmall
                ?.copyWith(fontSize: 14, color: AppColors.secondary)),
      ],
    );
  }

  Widget _buildWarrantySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Warranty',
            style: appTextTheme.titleSmall
                ?.copyWith(fontSize: 16, color: AppColors.secondary)),
        verticalSpaceTiny,
        Text(
            'All services undertaken by BookMyTask which are covered in the Warranty Policy will carry a warranty period as may be specified by BookMyTask for the Services offered. Warranty is restricted to the labour service only and any materials or consumables used in the warranty will be chargeable.',
            style: appTextTheme.displaySmall
                ?.copyWith(fontSize: 14, color: AppColors.secondary)),
      ],
    );
  }
}

//kIsWeb

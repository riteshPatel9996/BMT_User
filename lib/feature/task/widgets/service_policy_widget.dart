import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ServicePolicyWidget extends StatelessWidget {
  const ServicePolicyWidget({super.key, this.isCart = false});
  final bool isCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: isCart ==true ? EdgeInsets.zero :  const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCart ==true? Colors.transparent: const Color(0xffF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isCart ==true ?Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
            Text(
              'Service Policies',
              style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: kIsWeb ? FontWeight.w400 : FontWeight.w500),
            ),
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: const Icon(
                Icons.cancel,
                color: AppColors.secondary,
                size: 30,
              ),
            ),
          ],) :
          Text(
            'Service Policies',
            style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: kIsWeb ? FontWeight.w400 : FontWeight.w500),
          ),
          verticalSpaceSmall,
          Text(
            'We understand in some cases you may need to cancel or reschedule a Scheduled Task, please refer our Terms of Service for details of the Cancellation and Rescheduling Policy.',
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
                                child: policyTable(context),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              policyTable(context),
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
                    policyTable(context),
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

  Widget policyTable(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffCACACA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildTableRow(context, 'Cancel or Reschedule Task', 'Charges',
              isHeader: true),
          _buildTableRow(
              context, '3 Hours prior to the scheduled time', 'Free'),
          _buildTableRow(context, 'Taskman not assigned', 'Free'),
          _buildTableRow(
              context, 'Within 3 Hours to the scheduled time', 'Upto INR 150'),
        ],
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, String left, String right,
      {bool isHeader = false}) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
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
                fontSize: isMobile ? 14 : 16,
                fontWeight: isHeader ? FontWeight.w500 : FontWeight.w400,
                color: AppColors.greyColor2,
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
                fontSize: isMobile ? 14 : 16,
                fontWeight: isHeader ? FontWeight.w500 : FontWeight.w400,
                color: AppColors.greyColor2,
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
                ?.copyWith(fontSize: kIsWeb ? 16 : 16.sp, color: AppColors.secondary)),
        verticalSpaceTiny,
        Text(
            'A refund request shall be processed within 10 working days, after completion of verification and confirmation of approval of the refund as per our Refund Policy.',
            style: appTextTheme.displaySmall
                ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp, color: AppColors.secondary)),
      ],
    );
  }

  Widget _buildWarrantySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Warranty',
            style: appTextTheme.titleSmall
                ?.copyWith(fontSize: kIsWeb ? 16 : 16.sp, color: AppColors.secondary)),
        verticalSpaceTiny,
        Text(
            'All services undertaken by BookMyTask which are covered in the Warranty Policy will carry a warranty period as may be specified by BookMyTask for the Services offered. Warranty is restricted to the labour service only and any materials or consumables used in the warranty will be chargeable.',
            style: appTextTheme.displaySmall
                ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp, color: AppColors.secondary)),
      ],
    );
  }
}

//kIsWeb

class ServicePolicyWidgetWeb extends StatelessWidget {
  const ServicePolicyWidgetWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      constraints: const BoxConstraints(
        minHeight: 200,
        minWidth: 300,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Service Policies',
              style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: kIsWeb ? FontWeight.w400 : FontWeight.w500),
            ),
            verticalSpaceSmall,
            Text(
              'We understand in some cases you may need to cancle or reschedule a Scheduled Task, please refer our Terms of Service for details of the Cancellation and Rescheduling Policy.',
              style: appTextTheme.displaySmall?.copyWith(
                  fontSize: kIsWeb ? 16 : 14, color: AppColors.secondary),
              softWrap: true,
              overflow: TextOverflow.visible,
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                  child: policyTable(context),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                policyTable(context),
                                verticalSpaceRegular,
                                _buildRefundsSection(),
                                verticalSpaceRegular,
                                _buildWarrantySection(),
                              ],
                            );
                    },
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      policyTable(context),
                      verticalSpaceRegular,
                      _buildRefundsSection(),
                      verticalSpaceRegular,
                      _buildWarrantySection(),
                    ],
                  )
          ],
        ),
      ),
    );
  }

  Widget policyTable(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    TextStyle cellStyle = TextStyle(
      fontSize: isMobile ? 14 : 16,
      color: AppColors.greyColor2,
    );
    TextStyle headerStyle = cellStyle.copyWith(fontWeight: FontWeight.w500);

    return Table(
      border: TableBorder.all(color: const Color(0xffCACACA)),
      columnWidths: const {
        0: FlexColumnWidth(7),
        1: FlexColumnWidth(3),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Cancel or Reschedule Task', style: headerStyle),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Charges', style: headerStyle),
            ),
          ],
        ),
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child:
                  Text('3 Hours prior to the scheduled time', style: cellStyle),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Free', style: cellStyle),
            ),
          ],
        ),
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Taskman not assigned', style: cellStyle),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Free', style: cellStyle),
            ),
          ],
        ),
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Within 3 Hours to the scheduled time',
                  style: cellStyle),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Upto INR 150', style: cellStyle),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRefundsSection() {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 80,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Refunds',
              style: appTextTheme.titleSmall
                  ?.copyWith(fontSize: kIsWeb ? 16 : 16.sp, color: AppColors.secondary)),
          verticalSpaceTiny,
          Text(
            'A refund request shall be processed within 10 working days, after completion of verification and confirmation of approval of the refund as per our Refund Policy.',
            style: appTextTheme.displaySmall
                ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp, color: AppColors.secondary),
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
        ],
      ),
    );
  }

  Widget _buildWarrantySection() {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Warranty',
              style: appTextTheme.titleSmall
                  ?.copyWith(fontSize: kIsWeb ? 16 : 16.sp, color: AppColors.secondary)),
          verticalSpaceTiny,
          Text(
            'All services undertaken by BookMyTask which are covered in the Warranty Policy will carry a warranty period as may be specified by BookMyTask for the Services offered. Warranty is restricted to the labour service only and any materials or consumables used in the warranty will be chargeable.',
            style: appTextTheme.displaySmall
                ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp, color: AppColors.secondary),
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
        ],
      ),
    );
  }
}

//kIsWeb

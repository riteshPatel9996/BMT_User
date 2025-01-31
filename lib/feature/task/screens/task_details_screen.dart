import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/gradients.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/core/widgets/checkmark_indicator.dart';
import 'package:bookmytask/feature/task/widgets/bmt_asuurance_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/paths.dart';
import '../../home/widgets/task_card.dart';
import '../../interior/web_widgets/faq.dart';
import '../widgets/add_task.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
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
                const TaskDetails(),
              ],
            );
          }),
    );
  }
}

class TaskDetails extends StatelessWidget {
  const TaskDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Stack(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  _buildPricingTiers(),
                  _buildServicesList(),
                  verticalSpaceMedium,
                  SymmetricPadding.horizontal(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 28),
                          decoration: BoxDecoration(
                            gradient: Gradients.secondaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text("Join Now",
                              style: appTextTheme.titleSmall?.copyWith(fontSize: 14)),
                        ),
                        horizontalSpaceTiny,
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 15),
                          decoration: BoxDecoration(
                            color: AppColors.orangeColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text("Register Now",
                              style: appTextTheme.titleSmall
                                  ?.copyWith(fontSize: 14, color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                  verticalSpaceMedium,
                  const BmTaskAssuranceCard(),
                  const TaskNotesCard(),
                  const ServiceProcedureCard(),
                  const FaqCard(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text("Best selling service",style: appTextTheme.titleMedium,),
                  ),
                  verticalSpaceRegular,
                  SizedBox(
                    height: 200,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildServiceCard(
                            'IKEA Assembly', 'Flat 30% off'),
                        _buildServiceCard(
                            'IKEA Assembly', 'Flat 30% off'),
                        _buildServiceCard(
                            'IKEA Assembly', 'Flat 30% off'),
                        horizontalSpaceRegular
                      ],
                    ),
                  ),
                  _buildServicePolicies(),
                  verticalSpaceLarge100
                ],
              ),
            ),
          ),
          Align(
              alignment: Alignment.bottomCenter,
              child: _buildAddTaskButton(context)),

        ],
      ),
    );
  }
  Widget buildTable() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Table(
        border: TableBorder.all(
          width: 1.5,
          color: Colors.grey.shade700,
          style: BorderStyle.solid,
        ),
        columnWidths: const <int, TableColumnWidth>{
          0: FlexColumnWidth(),
          1: FlexColumnWidth(),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: <TableRow>[
          TableRow(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Text(
                  'Cancel or Reschedule Task',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.0,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Text(
                  'Charges',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.0,
                  ),
                ),
              ),
            ],
          ),
          TableRow(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Text('3 Hours prior to the scheduled time'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Text('Free'),
              ),
            ],
          ),
          TableRow(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Text('Taskman not assigned'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Text('Free'),
              ),
            ],
          ),
          TableRow(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Text('Within 3 Hours to the scheduled time'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Text('Upto INR 150'),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildServiceCard(String title, String discount) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
            color: const Color(0xfff2f2f2)
        ),
        child: Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 144,
                height: 144,
                decoration: BoxDecoration(
                  image: const DecorationImage(image: AssetImage(AppPaths.carPersonIcon),fit: BoxFit.cover),
                    borderRadius: BorderRadius.circular(5),
                    color: const Color(0xff9a31b7)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment .start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                            colors: [Color(0xff61007D), Color(0xffB000E3)]),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        discount,
                        style: appTextTheme.titleSmall
                            ?.copyWith(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
              verticalSpaceSmall,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text('IKEA Assembly',
                    style: appTextTheme.headlineSmall?.copyWith(color:AppColors.primary)),
              ),
              verticalSpaceSmall,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text('Starting at ₹32 an hour',
                    style: appTextTheme.displaySmall?.copyWith(color:AppColors.secondary)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Electrical Service',
            style: appTextTheme.titleMedium,
          ),
          verticalSpaceMedium,
          Text(
            'Need electrical work? Just BookMyTask!\n'
            'Our licensed electricians handle any job, big or small, at a fixed hourly rate.',
            style: appTextTheme.headlineSmall?.copyWith(
              color: AppColors.greyColor2,
            ),
          ),
          verticalSpaceRegular,
          Text(
            'Pay only for the time spent on your project—total control over your expenses!',
            style: appTextTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingTiers() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPricingCard(
            title: 'Standard',
            color: Colors.white,
            boxColor: AppColors.primary,
          ),
          horizontalSpaceTiny,
          _buildPricingCard(
            title: 'Club',
            subtitle: 'Introductory offer',
            price: '₹50 for 3 months',
          ),
          horizontalSpaceTiny,
          _buildPricingCard(
            title: 'Enterprise',
            color: Colors.white,
            boxColor: AppColors.greyColor2,
            subtitle: 'Get',
            price: 'GST Tax Invoices',
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard({
    required String title,
    Color? color,
    String? subtitle,
    String? price,
    Color? boxColor,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: boxColor,
              gradient: boxColor == null ? Gradients.secondaryGradient : null,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Center(
              child: Text(
                title,
                style: appTextTheme.titleSmall?.copyWith(
                  color: color,
                ),
              ),
            ),
          ),
          verticalSpaceRegular,
          if (subtitle != null) ...[
            Text(
              subtitle,
              style: appTextTheme.displaySmall
                  ?.copyWith(color: Colors.grey.shade600),
            ),
          ],
          verticalSpaceTiny,
          if (price != null) ...[
            Text(price,
                style: appTextTheme.displaySmall?.copyWith(
                    color: AppColors.greyColor2,
                    fontWeight: FontWeight.w500,
                    fontSize: 14)),
          ],
        ],
      ),
    );
  }

  Widget _buildServicesList() {
    final services = [
      {
        'title': 'Home Scan Pro',
        'description':
            'Incase any extra time is leftover our Service Executive can assist with our exclusive Home Scan Pro Service for electrical installation at your premises'
      },
      {
        'title': 'Inspection & Consultation',
        'description':
            'Incase any extra time is leftover our Service Executive can assist with our exclusive Home Scan Pro Service for electrical installation at your premises'
      },
      {
        'title': 'Estimation',
        'description':
            'Incase any extra time is leftover our Service Executive can assist with our exclusive Home Scan Pro Service for electrical installation at your premises'
      },
      {
        'title': 'Repair and Maintenance',
        'description':
            'Incase any extra time is leftover our Service Executive can assist with our exclusive Home Scan Pro Service for electrical installation at your premises'
      },
      {
        'title': 'Installation or Removal',
        'description':
            'Incase any extra time is leftover our Service Executive can assist with our exclusive Home Scan Pro Service for electrical installation at your premises'
      },
      {
        'title': 'New Electrical Work',
        'description':
            'Incase any extra time is leftover our Service Executive can assist with our exclusive Home Scan Pro Service for electrical installation at your premises'
      },
    ];

    return Column(
      children: services.map((service) {
        return Column(
          children: [
            ExpansionTile(
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              iconColor: AppColors.greyColor2,
              collapsedIconColor: AppColors.greyColor2,
              title: Text(
                service['title']!,
                style: appTextTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              children: [
                Text(
                  service['description']!,
                  style: appTextTheme.displaySmall?.copyWith(
                    color: AppColors.greyColor2,
                    height: 1.2,
                  ),
                ),
              ],
            ),
            const SymmetricPadding.horizontal(
              child: CheckmarkIndicator(),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildAddTaskButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16.0),
          ),
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const AddTaskModelSheet(),
            );
          },
          child: const Text(
            'Add task',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServicePolicies() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffF2F2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Service Policies',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary
                )),
            const SizedBox(height: 8),
            Text(
              'We understand in some cases you may need to cancle or reschedule a Scheduled Task, please refer our Terms of Service for details of the Cancellation and Rescheduling Policy.',
              style:
                  appTextTheme.displaySmall?.copyWith(
                      fontSize: 14,
                      color: AppColors.secondary),
            ),
            const SizedBox(height: 16),
            _buildPolicyTable(),
            const SizedBox(height: 16),
            _buildRefundsSection(),
            const SizedBox(height: 16),
            _buildWarrantySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicyTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffCACACA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildTableRow('Cancel or Reschedule Task', 'Charges', isHeader: true),
          const Divider(height: 1, color: Color(0xffCACACA)),
          _buildTableRow('3 Hours prior to the scheduled time', 'Free'),
          const Divider(height: 1, color: Color(0xffCACACA)),
          _buildTableRow('Taskman not assigned', 'Free'),
          const Divider(height: 1, color: Color(0xffCACACA)),
          _buildTableRow('Within 3 Hours to the scheduled time', 'Upto INR 150'),
        ],
      ),
    );
  }

  Widget _buildTableRow(String left, String right, {bool isHeader = false}) {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              child: Text(
                left,
                style: appTextTheme.titleSmall?.copyWith(
                  color: const Color(0xff666666),
                  fontSize: 14,
                  fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Text(
              right,
              style: appTextTheme.titleSmall?.copyWith(
                color: const Color(0xff666666),
                fontSize: 14,
                fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefundsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Refunds', style: appTextTheme.titleSmall?.copyWith(fontSize: 16,color: AppColors.secondary)),
        verticalSpaceTiny,
        Text(
          'A refund request shall be processed within 10 working days, after completion of verification and confirmation of approval of the refund as per our Refund Policy.',
          style: appTextTheme.displaySmall?.copyWith(fontSize: 14,color: AppColors.secondary)
        ),
      ],
    );
  }

  Widget _buildWarrantySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Warranty', style: appTextTheme.titleSmall?.copyWith(fontSize: 16,color: AppColors.secondary)),
        verticalSpaceTiny,
        Text(
          'All services undertaken by BookMyTask which are covered in the Warranty Policy will carry a warranty period as may be specified by BookMyTask for the Services offered. Warranty is restricted to the labour service only and any materials or consumables used in the warranty will be chargeable.',
          style: appTextTheme.displaySmall?.copyWith(fontSize: 14,color: AppColors.secondary)
        ),
      ],
    );
  }
}

class TaskNotesCard extends StatelessWidget {
  const TaskNotesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffF2F2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Please note', style: appTextTheme.titleMedium),
            const SizedBox(height: 16),
            _buildNoteItem(
              title: 'Ladder:',
              content:
                  'Service executives do not carry ladder and we request if you can assist with one as may be required',
            ),
            const SizedBox(height: 12),
            _buildNoteItem(
              title: 'Warranty:',
              content:
                  'This covers only Service Warranty. In case any Spare parts are used they are not covered under warranty by BookMyTask',
            ),
            const SizedBox(height: 12),
            _buildNoteItem(
              title: 'Transit Charges:',
              content:
                  'Applicable in case Spare parts or material not available nearby and Service Executive needs to travel beyond 1 Kilometer of your service location.',
            ),
            const SizedBox(height: 12),
            _buildNoteItem(
              title: 'Electrical Task Only:',
              content:
                  'Our service executives are experts in their trade and might assist but cannot execute works like Masonary, carpentry, plumbing, cleaning, etc and you can book separate service as may be required',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteItem({required String title, required String content}) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
              text: '•   ',
              style: appTextTheme.titleSmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              )),
          TextSpan(
              text: title,
              style: appTextTheme.titleSmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              )),
          TextSpan(
              text: content,
              style: appTextTheme.titleSmall?.copyWith(
                fontSize: 12,
                color: AppColors.secondary,
                fontWeight: FontWeight.w400,
              )),
        ],
      ),
    );
  }
}
class FaqCard extends StatelessWidget {
  const FaqCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffF2F2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const FaqWidget(),
      ),
    );
  }
}

class ServiceProcedureCard extends StatelessWidget {
  const ServiceProcedureCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffF2F2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Service procedure', 
              style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary,
              )
            ),
            verticalSpaceRegular,
            _buildTimelineStep(
              icon:SvgPicture.asset( SvgPaths.distance, color:AppColors.secondary),
              title: 'Arrival',
              description: 'Service Executive shall greet and ask for water (if required), will start the service only after confirmation of One Time Password (OTP)',
              isFirst: true,
            ),
            _buildTimelineStep(
              icon:const Icon(Icons.search, color:AppColors.secondary),
              title: 'Consultation',
              description: 'Service Executive will discuss and understand the requirements and advise on the time and cost estimation also if any spare parts required',
            ),
            _buildTimelineStep(
              icon:SvgPicture.asset( SvgPaths.ruleSettings, color:AppColors.secondary),
              title: 'Execution',
              description: 'Once agreed the Service Executive shall initate the execution and procure the spare parts if requied from nearby stores (Add-On Service). Inspection charges shall be waived off incase of execution confirmation',
            ),
            _buildTimelineStep(
              icon:
              SvgPicture.asset( SvgPaths.logo, color:AppColors.secondary),
              title: 'Review',
              description: 'Service Executive shall inform once the work is completed and request you to review and confirm, end the work after confirmation of One Time Password (OTP)',
            ),
            _buildTimelineStep(
              icon: const Icon(Icons.star_border_outlined, color:AppColors.secondary),
              title: 'Service closure',
              description: 'Service Executive shall clean the area, share the Invoice and request feedback.',
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep({
    required Widget icon,
    required String title,
    required String description,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xffD9D9D9),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SizedBox(
                         width: 24,
                        height: 24,
                        child: Center(child: icon)),
                  )
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.primary,
                    ),
                  ),
              ],
            ),
          ),
          horizontalSpaceRegular,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: appTextTheme.bodyMedium?.copyWith(
                    color: AppColors.secondary
                  ),
                ),
                verticalSpaceSmall,
                Text(
                  description,
                  style: appTextTheme.displaySmall?.copyWith(
                    color: AppColors.secondary
                  ),
                ),
                SizedBox(height: isLast ? 0 : 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/gradients.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/core/widgets/checkmark_indicator.dart';
import 'package:bookmytask/feature/task/widgets/bmt_asuurance_card.dart';
import 'package:flutter/material.dart';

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
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildPricingTiers(),
            _buildServicesList(),
            _buildAddTaskButton(),
            const TaskNotesCard(),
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
            BmTaskAssuranceCard(),
            _buildServicePolicies(),
          ],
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

  Widget _buildAddTaskButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.purple,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'Add task',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildServicePolicies() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Service Policies',
              style: appTextTheme.titleMedium?.copyWith(
                color: Colors.purple,
                fontSize: 24,
              )),
          const SizedBox(height: 8),
          Text(
            'We understand in some cases you may need to cancle or reschedule a Scheduled Task, please refer our Terms of Service for details of the Cancellation and Rescheduling Policy.',
            style:
                appTextTheme.bodyMedium?.copyWith(color: AppColors.greyColor2),
          ),
          const SizedBox(height: 16),
          _buildPolicyTable(),
          const SizedBox(height: 16),
          _buildRefundsSection(),
          const SizedBox(height: 16),
          _buildWarrantySection(),
        ],
      ),
    );
  }

  Widget _buildPolicyTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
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
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: !isHeader
              ? BorderSide.none
              : BorderSide(color: Colors.grey[300]!),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              left,
              style: appTextTheme.bodyMedium?.copyWith(
                fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
          Text(
            right,
            style: appTextTheme.bodyMedium?.copyWith(
              fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal,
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
        Text('Refunds', style: appTextTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          'A refund request shall be processed within 10 working days, after completion of verification and confirmation of approval of the refund as per our Refund Policy.',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.greyColor2),
        ),
      ],
    );
  }

  Widget _buildWarrantySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Warranty', style: appTextTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          'All services undertaken by BookMyTask which are covered in the Warranty Policy will carry a warranty period as may be specified by BookMyTask for the Services offered. Warranty is restricted to the labour service only and any materials or consumables used in the warranty will be chargeable.',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.greyColor2),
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
          color: Colors.grey[50],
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
                color: AppColors.greyColor2,
                fontWeight: FontWeight.w400,
              )),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../model/booking_detail_model.dart';

class TaskmanDetailsCard extends StatelessWidget {
  final BookingDetailsModel data;

  const TaskmanDetailsCard({
    required this.data,
    super.key,
  });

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
            data.taskman != null ? "Assigned Taskman" : "Taskman Information",
            style: appTextTheme.bodyMedium
                ?.copyWith(color: AppColors.primary),
          ),
          verticalSpaceMedium,
          if (data.taskman != null) ...[
            _buildTaskmanInfo(),
          ] else ...[
            _buildNoTaskmanInfo(),
          ],
        ],
      ),
    );
  }

  Widget _buildTaskmanInfo() {
    return Row(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: Colors.grey[300],
          child: Icon(
            Icons.person,
            size: 30,
            color: Colors.grey[600],
          ),
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.taskman!.name ?? 'Taskman Name',
                style: appTextTheme.titleSmall
                    ?.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.bold),
              ),
              verticalSpaceTiny,
              Row(
                children: [
                  Icon(
                    Icons.star,
                    color: Colors.orange,
                    size: 16,
                  ),
                  horizontalSpaceTiny,
                  Text(
                    '${data.taskman!.ratingAvg?.toStringAsFixed(1) ?? '0.0'}',
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: Colors.black),
                  ),
                ],
              ),
              verticalSpaceTiny,
              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    color: Color(0xFF757575),
                    size: 16,
                  ),
                  horizontalSpaceTiny,
                  Text(
                    '${data.taskman!.numberHoursCompleted ?? 0} hours',
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () {
            // Navigate to taskman details page
          },
          child: Text(
            "Know your taskman >",
            style: appTextTheme.titleSmall
                ?.copyWith(
                    color: AppColors.primary,
                    fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildNoTaskmanInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'No taskman assigned yet',
          style: appTextTheme.headlineSmall
              ?.copyWith(color: Colors.grey[600]),
        ),
        verticalSpaceTiny,
        Text(
          'A taskman will be assigned shortly',
          style: appTextTheme.headlineSmall
              ?.copyWith(color: Colors.grey[400], fontSize: 12),
        ),
      ],
    );
  }
} 
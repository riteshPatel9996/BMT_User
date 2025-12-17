import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/app_utiles.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../model/booking_detail_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServiceListingCard extends StatelessWidget {
  final BookingDetailsModel data;

  const ServiceListingCard({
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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Task details",
                style:
                    appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
              ),
              Text(
                "Booking ID #${data.id.toString()}",
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary),
              )
            ],
          ),
          verticalSpaceMedium,
          _buildServicesList(),
        ],
      ),
    );
  }

  Widget _buildServicesList() {
    if (data.services != null && data.services!.isNotEmpty) {
      return Column(
        children: [
          for (int i = 0; i < data.services!.length; i++) ...[
            if (i > 0) verticalSpaceMedium,
            _buildServiceItem(data.services![i], i),
          ],
        ],
      );
    } else if (data.pricingBreakdown?.items != null &&
        data.pricingBreakdown!.items!.isNotEmpty) {
      // Fallback: Extract service info from pricing breakdown
      return Column(
        children: [
          for (int i = 0; i < data.pricingBreakdown!.items!.length; i++) ...[
            if (i > 0) verticalSpaceMedium,
            _buildFallbackServiceItem(data.pricingBreakdown!.items![i], i),
          ],
        ],
      );
    } else {
      return _buildNoServiceInfo();
    }
  }

  Widget _buildServiceItem(ServiceDetails service, int index) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.electrical_services_rounded,
          color: Color(0xffD9D9D9),
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    service.name ?? 'Service Name',
                    style: appTextTheme.titleSmall
                        ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 16 : 16.sp),
                  ),
                  Text(
                    '₹250',
                    style: appTextTheme.headlineSmall?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              verticalSpaceTiny,
              Row(
                children: [
                  Text(
                    data.categories?.isNotEmpty == true
                        ? data.categories![0].name ?? 'Category'
                        : 'Category',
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
                    AppUtils.formatDuration(service.avgDuration),
                    style: appTextTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF6A6A6A),
                    ),
                  ),
                ],
              ),
              verticalSpaceTiny,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackServiceItem(dynamic item, int index) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.electrical_services_rounded,
          color: Color(0xffD9D9D9),
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name ?? 'Service Name',
                style: appTextTheme.titleSmall
                    ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 18 : 18.sp),
              ),
              verticalSpaceTiny,
              Row(
                children: [
                  Text(
                    'Service',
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
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNoServiceInfo() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.electrical_services_rounded,
          color: Color(0xffD9D9D9),
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Service information not available',
                style: appTextTheme.titleSmall
                    ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 18 : 18.sp),
              ),
              verticalSpaceTiny,
              Text(
                'Please contact support for assistance',
                style: appTextTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

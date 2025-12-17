import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../providers/booking_notifier.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SelectedAddonsDisplay extends ConsumerWidget {
  const SelectedAddonsDisplay({
    super.key,
    this.showTitle = true,
    this.title = "Selected Add-ons",
    this.showPrice = true,
    this.addons, // Add optional addons parameter
  });

  final bool showTitle;
  final String title;
  final bool showPrice;
  final List<AddOnModel>? addons; // Optional parameter for specific addons

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use provided addons if available, otherwise fall back to bookingProvider
    final selectedAddons = addons ?? ref.watch(bookingProvider).addons;

    if (selectedAddons.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...selectedAddons.map((addon) => _buildAddonItem(addon)),
      ],
    );
  }

  Widget _buildAddonItem(AddOnModel addon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              addon.name ?? "Add-on",
              style: appTextTheme.headlineSmall?.copyWith(
                fontSize: kIsWeb ? 16 : 16.sp,
                color: const Color(0xFF6A6A6A),
              ),
            ),
          ),
          Text(
            addon.preBookingFinalPrice?.toInt() == 0
                ? "Free"
                : "₹${addon.preBookingFinalPrice?.toInt() ?? 0}",
            style: appTextTheme.headlineSmall
                ?.copyWith(color: AppColors.secondary, fontSize: kIsWeb ? 16 : 16.sp),
          ),
        ],
      ),
    );
  }
}
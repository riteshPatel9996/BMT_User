import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:super_tooltip/super_tooltip.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../model/addon_model.dart';


class CommonAddonListTile extends StatelessWidget {
  final AddOnModel addon;
  final bool isSelected;
  final Color? buttonColor;
  final Gradient? buttonGradient;
  final Color? textColor;
  final MembershipType? membershipType;
  final VoidCallback? onTap;
  final bool isWeb;

  const CommonAddonListTile({
    super.key,
    required this.addon,
    required this.isSelected,
    this.buttonColor,
    this.buttonGradient,
    this.textColor,
    required this.membershipType,
    this.onTap,
    this.isWeb = false,
  });

  @override
  Widget build(BuildContext context) {
    final tooltipController = SuperTooltipController();

    return Padding(
      padding: EdgeInsets.only(right: isWeb ? 16 : 0),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
              border: Border.all(width: 1, color: const Color(0xffCACACA)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16),
              child: isWeb ? _buildWebLayout(tooltipController) : _buildMobileLayout(tooltipController),
            ),
          ),
          verticalSpaceSmall,
        ],
      ),
    );
  }

  Widget _buildWebLayout(SuperTooltipController tooltipController) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  addon.name ?? "Spares Procurement",
                  style: appTextTheme.titleSmall,
                ),
                horizontalSpaceTiny,
                _buildTooltip(tooltipController),
              ],
            ),
            verticalSpaceRegular,
            Row(
              children: [
                Text(
                  "₹${addon.price?.toInt() ?? 0}",
                  style: appTextTheme.headlineSmall?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: AppColors.secondary,
                    fontSize: kIsWeb ? 16 : 14,
                  ),
                ),
                horizontalSpaceSmall,
                Text(
                  "₹${addon.preBookingFinalPrice?.toInt() ?? 0}",
                  style: appTextTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 16 : 14,
                  ),
                ),
              ],
            ),
          ],
        ),
        horizontalSpaceSemiLarge,
        _buildActionButton(),
      ],
    );
  }

  Widget _buildMobileLayout(SuperTooltipController tooltipController) {
    return Row(
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      addon.name ?? "Spares Procurement",
                      style: appTextTheme.titleSmall,
                    ),
                  ),
                  horizontalSpaceTiny,
                  _buildTooltip(tooltipController),
                ],
              ),
              verticalSpaceRegular,
              Row(
                children: [
                  Text(
                    "₹${addon.price?.toInt() ?? 0}",
                    style: appTextTheme.headlineSmall?.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: AppColors.secondary,
                      fontSize: kIsWeb ? 16 : 14,
                    ),
                  ),
                  horizontalSpaceSmall,
                  Text(
                    "₹${addon.preBookingFinalPrice?.toInt() ?? 0}",
                    style: appTextTheme.headlineSmall?.copyWith(
                      color: AppColors.primary,
                      fontSize: kIsWeb ? 16 : 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        horizontalSpaceSemiLarge,
        _buildActionButton(),
      ],
    );
  }

  Widget _buildTooltip(SuperTooltipController tooltipController) {
    return GestureDetector(
      onTap: () async {
        await tooltipController.showTooltip();
      },
      child: SuperTooltip(
        controller: tooltipController,
        showBarrier: true,
        barrierColor: Colors.transparent,
        backgroundColor: const Color(0xFFEBEBEB),
        popupDirection: TooltipDirection.down,
        arrowLength: 20,
        arrowBaseWidth: 40,
        borderColor: const Color(0xFFEBEBEB),
        arrowTipDistance: 15,
        borderRadius: 10,
        hasShadow: false,
        shadowColor: const Color(0xFFEBEBEB),
        shadowBlurRadius: 10,
        content: Container(
          width: 300,
          child: Text(
            _getTooltipText(),
            style: TextStyle(
              fontSize: kIsWeb ? 16 : 16.sp,
              height: 1.5,
              color: Color(0xFF6A6A6A),
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        child: const Icon(
          Icons.info_outline,
          color: AppColors.secondary,
          size: 16,
        ),
      ),
    );
  }

  String _getTooltipText() {
    if (addon.name?.toLowerCase().contains('spares procurement') == true) {
      return "To save you the trouble, our Taskman will fetch the required spare parts for you from any nearby store (30 Mins) 🛠️✨ A small convenience fee applies for the same. Please note: The cost of the spare is not included in the booking fee. You'll receive the original purchase bill from the store.";
    } else {
      return "Some tasks, like working at heights or moving heavy materials, require an extra pair of hands 🧑‍🔧👷‍♂️! For these bigger jobs, an additional helper will accompany our Lead Taskman to ensure things get done faster and more efficiently.";
    }
  }

  Widget _buildActionButton() {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isSelected || addon.preBookingFinalPrice?.toInt() == 0 ? 10 : 16,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isSelected ? Colors.transparent : buttonColor,
          gradient: isSelected ? null : buttonGradient,
          border: isSelected
              ? Border.all(
                  width: 1,
                  color: buttonGradient != null
                      ? const Color(0xFFFF9800)
                      : (buttonColor ?? AppColors.primary),
                )
              : null,
        ),
        child: Text(
          _getButtonText(),
          style: appTextTheme.headlineSmall?.copyWith(
            fontSize: kIsWeb ? 16 : 14,
            color: isSelected
                ? (buttonGradient != null
                    ? const Color(0xFFFF9800)
                    : (buttonColor ?? AppColors.primary))
                : textColor,
          ),
        ),
      ),
    );
  }

  String _getButtonText() {
    if (addon.preBookingFinalPrice?.toInt() == 0) {
      return "Free for you!";
    } else if (isSelected) {
      return "Added";
    } else {
      return "Add to list";
    }
  }
}

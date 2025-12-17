import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:super_tooltip/super_tooltip.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../model/addon_model.dart';
import '../../service/service_addon_handler.dart';
import 'addon_list_tile.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Common addon widgets that can be shared between mobile and web platforms
/// These widgets handle the UI rendering while the business logic is managed by ServiceAddonHandler

class AddonWidgetBuilder {
  static Widget buildAddonWidget(
    AddOnModel addon,
    ServiceAddonHandler handler, {
    bool isWeb = false,
  }) {
    final isSelected = handler.isAddonSelected(addon);
    final membershipType = addon.membershipType;
    final buttonStyling =
        handler.getButtonStylingByMembershipType(membershipType);

    final addonType = addon.addonType;
    if (addonType == null) {
      // Default to direct pricing for null addon types
      return DirectAddonWidget(
        addon: addon,
        isSelected: isSelected,
        buttonStyling: buttonStyling,
        onTap: addon.preBookingFinalPrice?.toInt() == 0
            ? null
            : () => handler.handleAddonSelection(addon),
        isWeb: isWeb,
      );
    }

    switch (addonType) {
      case AddonType.direct:
        return DirectAddonWidget(
          addon: addon,
          isSelected: isSelected,
          buttonStyling: buttonStyling,
          onTap: addon.preBookingFinalPrice?.toInt() == 0
              ? null
              : () => handler.handleAddonSelection(addon),
          isWeb: isWeb,
        );

      case AddonType.typeBased:
        return TypeBasedAddonWidget(
          addon: addon,
          isSelected: isSelected,
          buttonStyling: buttonStyling,
          selectedOptionId: handler.addonSelections[addon.id]
              ?['selectedOptionId'],
          onOptionSelected: (optionName) => handler.handleAddonSelection(
            addon,
            data: {'selectedOptionId': optionName},
          ),
          isWeb: isWeb,
        );

      case AddonType.optionBased:
        return OptionBasedAddonWidget(
          addon: addon,
          buttonStyling: buttonStyling,
          optionId: handler.optionId,
          isWeb: isWeb,
        );

      case AddonType.countBased:
        return CountBasedAddonWidget(
          addon: addon,
          buttonStyling: buttonStyling,
          currentCount: handler.addonSelections[addon.id]?['count'] ?? 0,
          onCountChanged: (count) => handler.handleAddonSelection(
            addon,
            data: {'count': count},
          ),
          isWeb: isWeb,
        );

      case AddonType.multipleServices:
        return MultipleServicesAddonWidget(
          addon: addon,
          isSelected: isSelected,
          buttonStyling: buttonStyling,
          selectedServiceIds: handler.addonSelections[addon.id]
                  ?['selectedServiceIds'] ??
              <int>[],
          onServicesChanged: (serviceIds) => handler.handleAddonSelection(
            addon,
            data: {'selectedServiceIds': serviceIds},
          ),
          isWeb: isWeb,
        );
    }
  }
}

/// Direct Addon Widget - Simple toggle selection
class DirectAddonWidget extends StatelessWidget {
  final AddOnModel addon;
  final bool isSelected;
  final Map<String, dynamic> buttonStyling;
  final VoidCallback? onTap;
  final bool isWeb;

  const DirectAddonWidget({
    super.key,
    required this.addon,
    required this.isSelected,
    required this.buttonStyling,
    this.onTap,
    this.isWeb = false,
  });

  @override
  Widget build(BuildContext context) {
    return CommonAddonListTile(
      addon: addon,
      isSelected: isSelected,
      buttonColor: buttonStyling['buttonColor'],
      buttonGradient: buttonStyling['buttonGradient'],
      textColor: buttonStyling['textColor'],
      membershipType: addon.membershipType,
      onTap: onTap,
      isWeb: isWeb,
    );
  }
}

/// Type Based Addon Widget - Radio button selection
class TypeBasedAddonWidget extends StatelessWidget {
  final AddOnModel addon;
  final bool isSelected;
  final Map<String, dynamic> buttonStyling;
  final String? selectedOptionId;
  final Function(String) onOptionSelected;
  final bool isWeb;

  const TypeBasedAddonWidget({
    super.key,
    required this.addon,
    required this.isSelected,
    required this.buttonStyling,
    this.selectedOptionId,
    required this.onOptionSelected,
    this.isWeb = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        border: Border.all(width: 1, color: const Color(0xffCACACA)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name
            Text(
              addon.name ?? "Type Based Addon",
              style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
            verticalSpaceMedium,
            if (addon.pricingDetails != null) ...[
              ...addon.pricingDetails!
                  .where((detail) => detail.optionName != null)
                  .map((detail) => _buildOption(detail)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOption(PricingDetail detail) {
    final isOptionSelected = selectedOptionId == detail.optionName;

    return GestureDetector(
      onTap: () => onOptionSelected(detail.optionName!),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: isOptionSelected ? const Color(0xff616161) : Colors.white,
          border: Border.all(width: 1, color: const Color(0xffCACACA)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isOptionSelected ? Colors.transparent : Colors.white,
                border: Border.all(
                  color: isOptionSelected
                      ?  Colors.white
                      : const Color(0xffCACACA),
                  width: 2,
                ),
              ),
              child: isOptionSelected ?Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ) : null,
            ),

            horizontalSpaceSmall,

            // Option content
            Expanded(
              child: Text(
                detail.optionName ?? "Option",
                style: appTextTheme.titleSmall?.copyWith(
                  color:
                      isOptionSelected ? Colors.white : AppColors.primary,
                ),
              ),
            ),

            // Price
            Text(
              "₹${detail.preBookingFinalPrice?.toInt() ?? 0}",
              style: appTextTheme.bodySmall?.copyWith(
                color:
                    isOptionSelected ? Colors.white : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Option Based Addon Widget - Auto-selected based on question option
class OptionBasedAddonWidget extends StatelessWidget {
  final AddOnModel addon;
  final Map<String, dynamic> buttonStyling;
  final int? optionId;
  final bool isWeb;

  const OptionBasedAddonWidget({
    super.key,
    required this.addon,
    required this.buttonStyling,
    this.optionId,
    this.isWeb = false,
  });

  @override
  Widget build(BuildContext context) {
    final buttonColor = buttonStyling['buttonColor'];
    final buttonGradient = buttonStyling['buttonGradient'];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        border: Border.all(width: 1, color: const Color(0xffCACACA)),
      ),
      child: Column(
        children: [
          if (addon.pricingDetails != null) ...[
            ...addon.pricingDetails!
                .where((detail) =>
                    detail.questionOptionId != null &&
                    detail.questionOptionId == optionId)
                .map((detail) => Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          isWeb
                              ? Flexible(child: _buildContent(detail))
                              : Expanded(child: _buildContent(detail)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: buttonColor,
                              gradient: buttonGradient,
                            ),
                            child: Text(
                              "Selected",
                              style: appTextTheme.headlineSmall?.copyWith(
                                fontSize: kIsWeb ? 14 : 14.sp,
                                color:
                                    buttonStyling['textColor'] ?? Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
          ],
        ],
      ),
    );
  }

  Widget _buildContent(PricingDetail detail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          addon.name ?? "Option Based Addon",
          style: appTextTheme.titleMedium,
        ),
        verticalSpaceTiny,
        Row(
          children: [
            Text(
              "₹${detail.price?.toInt() ?? 0}",
              style: appTextTheme.displaySmall?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: AppColors.secondary,
              ),
            ),
            horizontalSpaceTiny,
            Text(
              "₹${detail.preBookingFinalPrice?.toInt() ?? 0}",
              style: appTextTheme.displaySmall?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Count Based Addon Widget - Increment/decrement counter
class CountBasedAddonWidget extends StatefulWidget {
  final AddOnModel addon;
  final Map<String, dynamic> buttonStyling;
  final int currentCount;
  final Function(int) onCountChanged;
  final bool isWeb;

  const CountBasedAddonWidget({
    super.key,
    required this.addon,
    required this.buttonStyling,
    required this.currentCount,
    required this.onCountChanged,
    this.isWeb = false,
  });

  @override
  State<CountBasedAddonWidget> createState() => _CountBasedAddonWidgetState();
}

class _CountBasedAddonWidgetState extends State<CountBasedAddonWidget> {
  final SuperTooltipController tooltipController = SuperTooltipController();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        border: Border.all(width: 1, color: const Color(0xffCACACA)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.addon.name ?? "Count Based Addon",
                        style: appTextTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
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
                        "₹${widget.addon.price?.toInt() ?? 0}",
                        style: appTextTheme.headlineSmall?.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: AppColors.secondary,
                          fontSize: kIsWeb ? 14 : 14.sp,
                        ),
                      ),
                      horizontalSpaceSmall,
                      Text(
                        "₹${widget.addon.preBookingFinalPrice?.toInt() ?? 0}",
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: AppColors.primary,
                          fontSize: kIsWeb ? 14 : 14.sp,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              children: [
                GestureDetector(
                  onTap: widget.currentCount > 0
                      ? () => widget.onCountChanged(widget.currentCount - 1)
                      : null,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: widget.currentCount > 0
                          ? const Color(0xffE0E0E0)
                          : const Color(0xffE0E0E0),
                    ),
                    child: Icon(
                      Icons.remove,
                      size: 18,
                      color: widget.currentCount > 0
                          ? const Color(0xffB0B0B0)
                          : const Color(0xffB0B0B0),
                    ),
                  ),
                ),
                horizontalSpaceSmall,
                Text(
                  widget.currentCount.toString(),
                  style: appTextTheme.labelMedium?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                horizontalSpaceSmall,
                GestureDetector(
                  onTap: () => widget.onCountChanged(widget.currentCount + 1),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: const Color(0xff606060),
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
    if (widget.addon.name?.toLowerCase().contains('spares procurement') ==
        true) {
      return "To save you the trouble, our Taskman will fetch the required spare parts for you from any nearby store (30 Mins) 🛠️✨ A small convenience fee applies for the same. Please note: The cost of the spare is not included in the booking fee. You'll receive the original purchase bill from the store.";
    } else {
      return "Some tasks, like working at heights or moving heavy materials, require an extra pair of hands 🧑‍🔧👷‍♂️! For these bigger jobs, an additional helper will accompany our Lead Taskman to ensure things get done faster and more efficiently.";
    }
  }
}

/// Multiple Services Addon Widget - Checkbox selection
class MultipleServicesAddonWidget extends StatelessWidget {
  final AddOnModel addon;
  final bool isSelected;
  final Map<String, dynamic> buttonStyling;
  final List<int> selectedServiceIds;
  final Function(List<int>) onServicesChanged;
  final bool isWeb;

  const MultipleServicesAddonWidget({
    super.key,
    required this.addon,
    required this.isSelected,
    required this.buttonStyling,
    required this.selectedServiceIds,
    required this.onServicesChanged,
    this.isWeb = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        border: Border.all(width: 1, color: const Color(0xffCACACA)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              addon.name ?? "Multiple Services Addon",
              style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
            verticalSpaceRegular,
            if (addon.pricingDetails != null) ...[
              ...addon.pricingDetails!.map((detail) => _buildService(detail)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildService(PricingDetail detail) {
    final isServiceSelected = selectedServiceIds.contains(detail.serviceId);

    return GestureDetector(
      onTap: () {
        List<int> newSelectedIds = List.from(selectedServiceIds);
        if (isServiceSelected) {
          if (detail.serviceId != null) {
            newSelectedIds.remove(detail.serviceId!);
          }
        } else {
          if (detail.serviceId != null) {
            newSelectedIds.add(detail.serviceId!);
          }
        }
        onServicesChanged(newSelectedIds);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: isServiceSelected ? AppColors.secondary : Colors.white,
          border: Border.all(width: 1, color: const Color(0xffCACACA)),
        ),
        child: Row(
          children: [
            // Custom Checkbox - Filled Container with Tick Mark
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isServiceSelected
                      ? Colors.white
                      : const Color(0xffCACACA),
                  width: 1,
                ),
              ),
              child: isServiceSelected
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),

            horizontalSpaceSmall,

            // Service content
            Expanded(
              child: Text(
                detail.serviceName ?? "Service",
                style: appTextTheme.titleSmall?.copyWith(
                  color: isServiceSelected ? Colors.white : AppColors.primary,
                ),
              ),
            ),

            // Price
            Text(
              "₹${detail.preBookingFinalPrice?.toInt() ?? 0}",
              style: appTextTheme.titleSmall?.copyWith(
                color: isServiceSelected ? Colors.white : AppColors.primary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

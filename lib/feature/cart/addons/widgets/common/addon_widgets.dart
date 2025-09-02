import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../model/addon_model.dart';
import '../../service/service_addon_handler.dart';
import 'addon_list_tile.dart';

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
    final buttonStyling = handler.getButtonStylingByMembershipType(membershipType);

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
          selectedOptionId: handler.addonSelections[addon.id]?['selectedOptionId'],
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
          selectedServiceIds: handler.addonSelections[addon.id]?['selectedServiceIds'] ?? <int>[],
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
      child: Column(
        children: [
          // Header with name and price
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: isWeb
                ? Row(
                    children: [
                      Expanded(child: _buildHeader()),
                    ],
                  )
                : _buildHeader(),
          ),

          // Options list
          if (addon.pricingDetails != null) ...[
            const Divider(height: 1),
            ...addon.pricingDetails!
                .where((detail) => detail.optionName != null)
                .map((detail) => _buildOption(detail)),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          addon.name ?? "Type Based Addon",
          style: appTextTheme.titleSmall,
        ),
        if (isWeb) ...[
          verticalSpaceRegular,
          Row(
            children: [
              Text(
                "₹${addon.price?.toInt() ?? 0}",
                style: appTextTheme.headlineSmall?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: AppColors.secondary,
                  fontSize: 14,
                ),
              ),
              horizontalSpaceSmall,
              Text(
                "₹${addon.preBookingFinalPrice?.toInt() ?? 0}",
                style: appTextTheme.headlineSmall?.copyWith(
                  color: AppColors.primary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ] else
          verticalSpaceRegular,
      ],
    );
  }

  Widget _buildOption(PricingDetail detail) {
    final isOptionSelected = selectedOptionId == detail.optionName;
    
    return GestureDetector(
      onTap: () => onOptionSelected(detail.optionName!),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: isWeb ? 8 : 8,
        ),
        child: Row(
          children: [
            isWeb
                ? Flexible(child: _buildOptionContent(detail))
                : Expanded(child: _buildOptionContent(detail)),
            // Custom Radio Button
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isOptionSelected ? AppColors.primary : Colors.grey[400]!,
                  width: 2,
                ),
                color: Colors.white,
              ),
              child: isOptionSelected
                  ? Container(
                      margin: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionContent(PricingDetail detail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          detail.optionName ?? "Option",
          style: appTextTheme.bodySmall?.copyWith(color: AppColors.primary),
        ),
        verticalSpaceTiny,
        Text(
          "₹${detail.preBookingFinalPrice?.toInt() ?? 0}",
          style: appTextTheme.displaySmall?.copyWith(
            color: AppColors.primary,
          ),
        ),
      ],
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
                          fontSize: 14,
                          color: buttonStyling['textColor'] ?? Colors.white,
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
          style: appTextTheme.titleSmall,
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
class CountBasedAddonWidget extends StatelessWidget {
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  addon.name ?? "Count Based Addon",
                  style: appTextTheme.titleSmall,
                ),
                Row(
                  children: [
                    Text(
                      "₹${addon.price?.toInt() ?? 0}",
                      style: appTextTheme.headlineSmall?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: AppColors.secondary,
                        fontSize: 14,
                      ),
                    ),
                    horizontalSpaceSmall,
                    Text(
                      "₹${addon.preBookingFinalPrice?.toInt() ?? 0}",
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: AppColors.primary,
                        fontSize: 14,
                      ),
                    ),
                    if (addon.unitLabel != null) ...[
                      Text(
                        "/${addon.unitLabel}",
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: AppColors.secondary,
                          fontSize: 14,
                        ),
                      ),
                    ]
                  ],
                )
              ],
            ),
            verticalSpaceRegular,
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: currentCount > 0 ? () => onCountChanged(currentCount - 1) : null,
                  child: Icon(
                    Icons.remove,
                    color: currentCount > 0
                        ? const Color(0xff6A6A6A)
                        : const Color(0xffEBEBEB),
                  ),
                ),
                horizontalSpaceSmall,
                Text(
                  "${currentCount.toString()} ${addon.unitLabel ?? ''}",
                  style: appTextTheme.bodySmall?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                horizontalSpaceSmall,
                InkWell(
                  onTap: () => onCountChanged(currentCount + 1),
                  child: Icon(
                    Icons.add,
                    color: currentCount > 0
                        ? AppColors.primary
                        : const Color(0xff6A6A6A),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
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
      child: Column(
        children: [
          // Header with name
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    addon.name ?? "Multiple Services Addon",
                    style: appTextTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),

          // Services list
          if (addon.pricingDetails != null) ...[
            const Divider(height: 1),
            ...addon.pricingDetails!.map((detail) => _buildService(detail)),
          ],
        ],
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            isWeb
                ? Flexible(child: _buildServiceContent(detail))
                : Expanded(child: _buildServiceContent(detail)),
            // Custom Checkbox
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                border: Border.all(
                  color: isServiceSelected ? AppColors.primary : Colors.grey[400]!,
                  width: 2,
                ),
                color: isServiceSelected ? AppColors.primary : Colors.white,
              ),
              child: isServiceSelected
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceContent(PricingDetail detail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          detail.serviceName ?? "Service",
          style: appTextTheme.bodySmall?.copyWith(color: AppColors.primary),
        ),
        verticalSpaceTiny,
        Text(
          "₹${detail.preBookingFinalPrice?.toInt() ?? 0}",
          style: appTextTheme.displaySmall?.copyWith(
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

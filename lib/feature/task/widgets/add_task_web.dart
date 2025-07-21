import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/screens/cart_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_tooltip/super_tooltip.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../providers/fetch_addons_provider.dart';
import '../models/addons_model.dart';
import '../service/task_service.dart';

class AddTaskWebModelSheet extends StatelessWidget {
  const AddTaskWebModelSheet(
      {this.service,
      this.isYourTaskList = false,
      this.currentAddons,
      required this.categoryId,
      this.packageId,
      this.packageBookingId,
      this.isPackageServiceBooking = false,
      this.optionId,
      super.key});
  final bool isYourTaskList;
  final ServiceModel? service;
  final List<AddOnModel>? currentAddons;
  final int categoryId;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;
  final int? optionId;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: AddTaskWebDetails(
        isYourTaskList: isYourTaskList,
        service: service,
        scrollController: ScrollController(),
        currentAddons: currentAddons,
        categoryId: categoryId,
        packageId: packageId,
        packageBookingId: packageBookingId,
        isPackageServiceBooking: isPackageServiceBooking,
        optionId: optionId,
      ),
    );
  }
}

class AddTaskWebDetails extends ConsumerStatefulWidget {
  const AddTaskWebDetails(
      {this.service,
      required this.scrollController,
      this.isYourTaskList = false,
      this.currentAddons,
      required this.categoryId,
      this.packageId,
      this.packageBookingId,
      this.isPackageServiceBooking = false,
      this.optionId,
      super.key});
  final bool isYourTaskList;
  final ServiceModel? service;
  final ScrollController scrollController;
  final List<AddOnModel>? currentAddons;
  final int categoryId;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;
  final int? optionId;

  @override
  ConsumerState<AddTaskWebDetails> createState() => _AddTaskWebDetailsState();
}

class _AddTaskWebDetailsState extends ConsumerState<AddTaskWebDetails> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  // Temporary list to hold selected addons until "Add task" or "Confirm" is clicked
  List<AddOnModel> tempSelectedAddons = [];

  // Function to get button styling based on membership type
  Map<String, dynamic> getButtonStylingByMembershipType(
      MembershipType? membershipType) {
    Color? buttonColor;
    Gradient? buttonGradient;

    if (membershipType == MembershipType.general) {
      buttonColor = AppColors.primary;
    } else if (membershipType == MembershipType.enterprise) {
      buttonColor = AppColors.secondary;
    } else if (membershipType == MembershipType.clubMembers) {
      buttonGradient = const LinearGradient(
        colors: [
          Color(0xffFFEA75),
          Color(0xffBD7611),
        ],
      );
    } else {
      buttonColor = AppColors.primary;
    }

    return {
      'buttonColor': buttonColor,
      'buttonGradient': buttonGradient,
    };
  }

  @override
  void initState() {
    super.initState();

    // Load current addons if editing existing task
    if (widget.isYourTaskList && widget.currentAddons != null) {
      tempSelectedAddons = List.from(widget.currentAddons!);
    }

    // Handle free addons after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleFreeAddons();
    });
  }

  Future<void> _handleFreeAddons() async {
    final addOns =
        await ref.read(addOnsProvider(widget.service?.id ?? 0).future);

    for (final addon in addOns) {
      if (addon.preBookingFinalPrice?.toInt() == 0) {
        // Only add to temporary list
        if (!tempSelectedAddons.any((a) => a.id == addon.id)) {
          setState(() {
            tempSelectedAddons.add(addon);
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final addOnsAsync = ref.watch(addOnsProvider(widget.service?.id ?? 0));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              widget.service?.name ?? "Electrical Service",
              style: appTextTheme.titleMedium,
            ),
          ),
          verticalSpaceMedium,
          Flexible(
            fit: FlexFit.loose,
            child: SingleChildScrollView(
              child: addOnsAsync.when(
                data: (addOns) {
                  if (addOns.isEmpty) {
                    return const Center(child: Text('No add-ons available'));
                  }
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if ((widget.service?.discountValue ?? 0) > 0)
                          Text(
                            "Prebook and save ${widget.service?.discountValue}%",
                            style: appTextTheme.titleMedium,
                          ),
                        verticalSpaceSmall,
                        if (kIsWeb)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: addOns.map((addon) {
                                final isSelected = tempSelectedAddons
                                    .any((selectedAddon) => selectedAddon.id == addon.id);
                                final membershipType = addon.membershipType;
                                final buttonStyling = getButtonStylingByMembershipType(
                                    membershipType);
                                final buttonColor = buttonStyling['buttonColor'];
                                final buttonGradient = buttonStyling['buttonGradient'];
                                return AddOnsListTile(
                                  addon: addon,
                                  isSelected: isSelected,
                                  tempSelectedAddons: tempSelectedAddons,
                                  buttonColor: buttonColor,
                                  buttonGradient: buttonGradient,
                                  membershipType: membershipType,
                                  onTap: addon.preBookingFinalPrice?.toInt() == 0
                                      ? null
                                      : () {
                                          setState(() {
                                            if (isSelected) {
                                              tempSelectedAddons.removeWhere(
                                                  (a) => a.id == addon.id);
                                            } else {
                                              tempSelectedAddons.add(addon);
                                            }
                                          });
                                        },
                                );
                              }).toList(),
                            ),
                          )
                        else
                          ...addOns.map((addon) {
                            final isSelected = tempSelectedAddons
                                .any((selectedAddon) => selectedAddon.id == addon.id);
                            final membershipType = addon.membershipType;
                            final buttonStyling =
                                getButtonStylingByMembershipType(membershipType);
                            final buttonColor = buttonStyling['buttonColor'];
                            final buttonGradient = buttonStyling['buttonGradient'];
                            return AddOnsListTile(
                              addon: addon,
                              isSelected: isSelected,
                              tempSelectedAddons: tempSelectedAddons,
                              buttonColor: buttonColor,
                              buttonGradient: buttonGradient,
                              membershipType: membershipType,
                              onTap: addon.preBookingFinalPrice?.toInt() == 0
                                  ? null
                                  : () {
                                      setState(() {
                                        if (isSelected) {
                                          tempSelectedAddons
                                              .removeWhere((a) => a.id == addon.id);
                                        } else {
                                          tempSelectedAddons.add(addon);
                                        }
                                      });
                                    },
                            );
                          }),
                      ],
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text(
                    "Error loading addons: ${error.toString()}",
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
          ),
          verticalSpaceMedium,
          SizedBox(
            width: double.infinity,
            child: ValueListenableBuilder<bool>(
              valueListenable: _isLoadingNotifier,
              builder: (context, isLoading, _) {
                return ElevatedButton(
                  onPressed: isLoading ? null : _handleButtonAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.0,
                          ),
                        )
                      : Text(
                          widget.isYourTaskList == true ? "Confirm" : "Add task",
                          style: appTextTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontSize: kIsWeb ? 24 : 18,
                            fontWeight:
                                kIsWeb ? FontWeight.w400 : FontWeight.w500,
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Handle button action for both confirm and add task modes
  Future<void> _handleButtonAction() async {

    _isLoadingNotifier.value = true;
    try {
      if (widget.isYourTaskList) {
        // For YourTaskList mode, just return the selected addons
        _isLoadingNotifier.value = false;
        Navigator.pop(context, tempSelectedAddons);
      } else {
        // For regular mode, update price breakdown and navigate to cart
        await ref.read(taskServiceProvider).updatePriceBreakdown(
              serviceId: widget.service?.id.toString(),
              optionId: widget.optionId,
              isFromPackage: !widget.isPackageServiceBooking &&
                  widget.service?.type == "PACKAGE",
              packageId: widget.packageId,
              isPackageServiceBooking: widget.isPackageServiceBooking,
            );

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => CartPage(
              optionId: widget.optionId,
              service: widget.service,
              selectedAddons: tempSelectedAddons,
              canEditAddons: true,
              packageId: widget.packageId,
              isFromPackage: !widget.isPackageServiceBooking &&
                  widget.service?.type == "PACKAGE",
              categoryId: widget.categoryId,
              packageBookingId: widget.packageBookingId,
              isPackageServiceBooking: widget.isPackageServiceBooking,
            ),
          ),
        );
      }
    } catch (e) {
      print('Error handling button action: $e');
      _isLoadingNotifier.value = false;
      if (widget.isYourTaskList) {
        Navigator.pop(context, tempSelectedAddons);
      }
    }
  }
}

//           showModalBottomSheet(
//                           context: context,
//                           isScrollControlled: true,
//                           backgroundColor: Colors.transparent,
//                           builder: (context) => AddNoteModelSheet(),
//                         );

class AddOnsListTile extends StatelessWidget {
  const AddOnsListTile(
      {super.key,
      required this.addon,
      required this.isSelected,
      required this.tempSelectedAddons,
      this.buttonColor,
      this.buttonGradient,
      required this.membershipType,
      required this.onTap});
  final AddOnModel addon;
  final bool isSelected;
  final List<AddOnModel> tempSelectedAddons;
  final Color? buttonColor;
  final Gradient? buttonGradient;
  final MembershipType? membershipType;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final tooltipController = SuperTooltipController();
    
    return Padding(
      padding: const EdgeInsets.only(right: kIsWeb ? 16 : 0),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
                border: Border.all(width: 1, color: const Color(0xffCACACA))),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16),
              child: Row(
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
                          GestureDetector(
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
                                  addon.name?.toLowerCase().contains('spares procurement') == true
                                      ? "To save you the trouble, our Taskman will fetch the required spare parts for you from any nearby store (30 Mins) 🛠️✨ A small convenience fee applies for the same. Please note: The cost of the spare is not included in the booking fee. You'll receive the original purchase bill from the store."
                                      : "Some tasks, like working at heights or moving heavy materials, require an extra pair of hands 🧑‍🔧👷‍♂️! For these bigger jobs, an additional helper will accompany our Lead Taskman to ensure things get done faster and more efficiently.",
                                  style: const TextStyle(
                                    fontSize: 16,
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
                          )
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
                  InkWell(
                      onTap: onTap,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: isSelected ||
                                    addon.preBookingFinalPrice?.toInt() == 0
                                ? 10
                                : 16,
                            vertical: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: buttonColor,
                          gradient: buttonGradient,
                        ),
                        child: Text(
                          addon.preBookingFinalPrice?.toInt() == 0
                              ? "Free for you!"
                              : isSelected
                                  ? "Selected"
                                  : "Add to list",
                          style: appTextTheme.headlineSmall?.copyWith(
                            fontSize: kIsWeb ? 16 : 14,
                            color: membershipType == MembershipType.general &&
                                        isSelected ||
                                    addon.preBookingFinalPrice?.toInt() == 0
                                ? AppColors.primary
                                : Colors.white,
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ),
          verticalSpaceSmall,
        ],
      ),
    );
  }
}

import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/screens/your_task_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../providers/fetch_addons_provider.dart';
import '../models/addons_model.dart';

class AddTaskModelSheet extends StatelessWidget {
  const AddTaskModelSheet({this.service, this.isYourTaskList = false, this.currentAddons, required this.categoryId, super.key});
  final bool isYourTaskList;
  final ServiceModel? service;
  final List<AddOnModel>? currentAddons;
  final int categoryId;

  static Future<void> showConditionally({
    required BuildContext context,
    required WidgetRef ref,
    required ServiceModel? service,
    required int categoryId,
    bool isYourTaskList = false,
  }) async {
    if (isYourTaskList) {
      if (context.mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) {
            return AddTaskModelSheet(
              service: service,
              isYourTaskList: isYourTaskList,
              categoryId: categoryId,
            );
          },
        );
      }
      return;
    }

    // Check if we should skip the modal for new tasks
    final shouldSkip = await _shouldSkipModal(ref, service);
    
    if (shouldSkip) {
      // Navigate directly to YourTaskList with empty addons and no addon editing capability
      if (context.mounted) {
        // Check if this is a package type
        final isPackage = service?.type == "PACKAGE";
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => YourTaskList(
              service: service,
              selectedAddons: [], // Empty addons for free services
              canEditAddons: false, // No addons available for editing
              packageId: isPackage ? service?.id : null,
              isFromPackage: isPackage,
              categoryId: categoryId,
            ),
          ),
        );
      }
    } else {
      if (context.mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) {
            return AddTaskModelSheet(
              service: service,
              isYourTaskList: isYourTaskList,
              categoryId: categoryId,
            );
          },
        );
      }
    }
  }

  static Future<bool> _shouldSkipModal(WidgetRef ref, ServiceModel? service) async {
    try {
      final discountValue = service?.discountValue ?? 0;
      if (discountValue == 100) {
        return true;
      }
      final addOns = await ref.read(addOnsProvider(service?.id ?? 0).future);
      if (addOns.isEmpty) {
        return true;
      }

      return false;
    } catch (e) {
      print('Error checking modal conditions: $e');
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.5, 0.94],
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
              AddTaskDetails(
                isYourTaskList: isYourTaskList,
                service: service,
                scrollController: scrollController,
                currentAddons: currentAddons,
                categoryId: categoryId,
              ),
            ],
          );
        },
      ),
    );
  }
}

class AddTaskDetails extends ConsumerStatefulWidget {
  const AddTaskDetails({this.service,
    required this.scrollController,
    this.isYourTaskList = false, 
    this.currentAddons, 
    required this.categoryId,
    super.key});
  final bool isYourTaskList;
  final ServiceModel? service;
  final ScrollController scrollController;
  final List<AddOnModel>? currentAddons;
  final int categoryId;

  @override
  ConsumerState<AddTaskDetails> createState() => _AddTaskDetailsState();
}

class _AddTaskDetailsState extends ConsumerState<AddTaskDetails> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  // Temporary list to hold selected addons until "Add task" or "Confirm" is clicked
  List<AddOnModel> tempSelectedAddons = [];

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
    final addOns = await ref.read(addOnsProvider(widget.service?.id ?? 0).future);
    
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
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              controller: widget.scrollController,
              padding: const EdgeInsets.all(16.0),
              children: [
                addOnsAsync.when(
                  data: (addOns) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.service?.name ?? "Electrical Service",
                            style: appTextTheme.titleMedium),
                        verticalSpaceMedium,
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F2F2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if ((widget.service?.discountValue ?? 0) > 0)
                                Text(
                                    "Prebook and save ${widget.service?.discountValue}%",
                                    style: appTextTheme.titleMedium),
                              verticalSpaceSmall,
                              ...addOns.map((addon) {
                                final isSelected = tempSelectedAddons
                                    .any((selectedAddon) => selectedAddon.id == addon.id);
                                    
                                final membershipType = addon.membershipType;
                                Color? buttonColor;
                                Gradient? buttonGradient;

                                if (membershipType == MembershipType.general) {
                                  buttonColor = AppColors.primary;
                                } else if (membershipType ==
                                    MembershipType.enterprise) {
                                  buttonColor = AppColors.secondary;
                                } else if (membershipType ==
                                    MembershipType.clubMembers) {
                                  buttonGradient = const LinearGradient(
                                    colors: [
                                      Color(0xffFFEA75),
                                      Color(0xffBD7611),
                                    ],
                                  );
                                }else{
                                  buttonColor =  AppColors.primary;
                                }

                                return Column(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color: Colors.white,
                                          border: Border.all(
                                              width: 1,
                                              color: const Color(0xffCACACA))),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 16.0, horizontal: 16),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                      addon.name ??
                                                          "Spares Procurement",
                                                      style: appTextTheme
                                                          .titleSmall,
                                                    ),
                                                    horizontalSpaceTiny,
                                                    const Icon(
                                                      Icons.info_outline,
                                                      color:
                                                          AppColors.secondary,
                                                      size: 16,
                                                    )
                                                  ],
                                                ),
                                                verticalSpaceRegular,
                                                Row(
                                                  children: [
                                                    Text(
                                                      "₹${addon.price?.toInt() ?? 0}",
                                                      style: appTextTheme
                                                          .headlineSmall
                                                          ?.copyWith(
                                                        decoration:
                                                            TextDecoration
                                                                .lineThrough,
                                                        color:
                                                            AppColors.secondary,
                                                      ),
                                                    ),
                                                    horizontalSpaceSmall,
                                                    Text(
                                                      "₹${addon.preBookingFinalPrice?.toInt() ?? 0}",
                                                      style: appTextTheme
                                                          .headlineSmall
                                                          ?.copyWith(
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            InkWell(
                                                onTap: addon.preBookingFinalPrice?.toInt() == 0 
                                                    ? null  // Free add-ons can't be toggled (they're always selected)
                                                    : () {
                                                        setState(() {
                                                          if (isSelected) {
                                                            tempSelectedAddons.removeWhere((a) => a.id == addon.id);
                                                          } else {
                                                            tempSelectedAddons.add(addon);
                                                          }
                                                        });
                                                    },
                                                child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal:
                                                          isSelected || addon.preBookingFinalPrice?.toInt() == 0 ? 10 : 16,
                                                      vertical: 16),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(10),
                                                    color: buttonColor,
                                                    gradient: buttonGradient,
                                                  ),
                                                  child: Text(
                                                    addon.preBookingFinalPrice?.toInt() == 0
                                                        ? "Free for you!"
                                                        : isSelected
                                                            ? "Selected"
                                                            : "Add to list",
                                                    style: appTextTheme
                                                        .headlineSmall
                                                        ?.copyWith(
                                                            color:membershipType == MembershipType.general && isSelected || addon.preBookingFinalPrice?.toInt() == 0
                                                                ? AppColors.primary
                                                                : Colors.white ,
                                                    ),
                                                  ),
                                                )),
                                          ],
                                        ),
                                      ),
                                    ),
                                    verticalSpaceSmall,
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(
                    child: Text(
                      "Error loading addons: ${error.toString()}",
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bottom Add Task Button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ValueListenableBuilder<bool>(
                valueListenable: _isLoadingNotifier,
                builder: (context, isLoading, _) {
                  return ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : widget.isYourTaskList == true
                            ? () async {
                                _isLoadingNotifier.value = true;
                                
                                try {
                                  // For YourTaskList, return the selected addons for processing
                                  _isLoadingNotifier.value = false;
                                  Navigator.pop(context, tempSelectedAddons); // Return selected addons
                                } catch (e) {
                                  print('Error confirming addons: $e');
                                  _isLoadingNotifier.value = false;
                                  Navigator.pop(context, tempSelectedAddons); // Return selected addons even on error
                                }
                              }
                            : () async {
                                _isLoadingNotifier.value = true;
                                
                                try {
                                  // Close the modal sheet first
                                  Navigator.pop(context);

                                  // Navigate to YourTaskList with selected addons
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) {
                                            _isLoadingNotifier.value = false;
                                            // Check if this is a package type
                                            final isPackage = widget.service?.type == "PACKAGE";
                                            return YourTaskList(
                                              service: widget.service,
                                              selectedAddons: tempSelectedAddons,
                                              canEditAddons: true, // Addons are available for editing
                                              packageId: isPackage ? widget.service?.id : null,
                                              isFromPackage: isPackage,
                                              categoryId: widget.categoryId,
                                            );
                                          }));
                                } catch (e) {
                                  print('Error adding task: $e');
                                  _isLoadingNotifier.value = false;
                                }
                              },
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
                            style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
                          ),
                  );
                }
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//           showModalBottomSheet(
//                           context: context,
//                           isScrollControlled: true,
//                           backgroundColor: Colors.transparent,
//                           builder: (context) => AddNoteModelSheet(),
//                         );

// import 'package:bookmytask/feature/task/models/service_model.dart';
// import 'package:bookmytask/feature/task/models/cart_item.dart';
// import 'package:bookmytask/feature/task/providers/cart_provider.dart';
// import 'package:bookmytask/feature/task/service/task_service.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:super_tooltip/super_tooltip.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/theme/text_theme.dart';
// import '../../../core/utility/design_utility.dart';
// import '../providers/fetch_addons_provider.dart';
// import '../models/addons_model.dart';
//
// class AddTaskWebModelSheet extends StatelessWidget {
//   const AddTaskWebModelSheet(
//       {this.service,
//       this.isYourTaskList = false,
//       this.currentAddons,
//       this.currentAddonSelections,
//       required this.categoryId,
//       this.packageId,
//       this.packageBookingId,
//       this.isPackageServiceBooking = false,
//       this.optionId,
//       super.key});
//   final bool isYourTaskList;
//   final ServiceModel? service;
//   final List<AddOnModel>? currentAddons;
//   final Map<int, dynamic>? currentAddonSelections;
//   final int categoryId;
//   final int? packageId;
//   final int? packageBookingId;
//   final bool isPackageServiceBooking;
//   final int? optionId;
//
//   @override
//   Widget build(BuildContext context) {
//     return IntrinsicHeight(
//       child: AddTaskWebDetails(
//         isYourTaskList: isYourTaskList,
//         service: service,
//         scrollController: ScrollController(),
//         currentAddons: currentAddons,
//         currentAddonSelections: currentAddonSelections,
//         categoryId: categoryId,
//         packageId: packageId,
//         packageBookingId: packageBookingId,
//         isPackageServiceBooking: isPackageServiceBooking,
//         optionId: optionId,
//       ),
//     );
//   }
// }
//
// class AddTaskWebDetails extends ConsumerStatefulWidget {
//   const AddTaskWebDetails(
//       {this.service,
//       required this.scrollController,
//       this.isYourTaskList = false,
//       this.currentAddons,
//       this.currentAddonSelections,
//       required this.categoryId,
//       this.packageId,
//       this.packageBookingId,
//       this.isPackageServiceBooking = false,
//       this.optionId,
//       super.key});
//   final bool isYourTaskList;
//   final ServiceModel? service;
//   final ScrollController scrollController;
//   final List<AddOnModel>? currentAddons;
//   final Map<int, dynamic>? currentAddonSelections;
//   final int categoryId;
//   final int? packageId;
//   final int? packageBookingId;
//   final bool isPackageServiceBooking;
//   final int? optionId;
//
//   @override
//   ConsumerState<AddTaskWebDetails> createState() => _AddTaskWebDetailsState();
// }
//
// class _AddTaskWebDetailsState extends ConsumerState<AddTaskWebDetails> {
//   final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
//   // Temporary list to hold selected addons until "Add task" or "Confirm" is clicked
//   List<AddOnModel> tempSelectedAddons = [];
//   // Map to store addon-specific data (count, selected options, etc.)
//   Map<int, dynamic> addonSelections = {};
//
//   // Function to get button styling based on membership type
//   Map<String, dynamic> getButtonStylingByMembershipType(
//       MembershipType? membershipType) {
//     Color? buttonColor;
//     Gradient? buttonGradient;
//
//     if (membershipType == MembershipType.general) {
//       buttonColor = AppColors.primary;
//     } else if (membershipType == MembershipType.enterprise) {
//       buttonColor = AppColors.secondary;
//     } else if (membershipType == MembershipType.clubMembers) {
//       buttonGradient = const LinearGradient(
//         colors: [
//           Color(0xffFFEA75),
//           Color(0xffBD7611),
//         ],
//       );
//     } else {
//       buttonColor = AppColors.primary;
//     }
//
//     return {
//       'buttonColor': buttonColor,
//       'buttonGradient': buttonGradient,
//     };
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Load current addons if editing existing task
//     if (widget.isYourTaskList && widget.currentAddons != null) {
//       tempSelectedAddons = List.from(widget.currentAddons!);
//     }
//
//     // Load current addon selections if editing existing task
//     if (widget.isYourTaskList && widget.currentAddonSelections != null) {
//       addonSelections = Map.from(widget.currentAddonSelections!);
//     }
//
//     // Handle free addons after the widget is built
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _handleFreeAddons();
//     });
//   }
//
//   Future<void> _handleFreeAddons() async {
//     final addOns =
//         await ref.read(addOnsProvider(widget.service?.id ?? 0).future);
//
//     for (final addon in addOns) {
//       if (addon.preBookingFinalPrice?.toInt() == 0) {
//         // Only add to temporary list
//         if (!tempSelectedAddons.any((a) => a.id == addon.id)) {
//           setState(() {
//             tempSelectedAddons.add(addon);
//           });
//         }
//       }
//     }
//   }
//
//   // Check if an addon is selected based on its type
//   bool isAddonSelected(AddOnModel addon) {
//     switch (addon.addonType) {
//       case AddonType.direct:
//         return tempSelectedAddons.any((a) => a.id == addon.id);
//       case AddonType.typeBased:
//         final selection = addonSelections[addon.id];
//         return selection != null && selection['selectedOptionId'] != null;
//       case AddonType.optionBased:
//         // Auto-selected based on question option
//         return true;
//       case AddonType.countBased:
//         final selection = addonSelections[addon.id];
//         return selection != null && selection['count'] > 0;
//       case AddonType.multipleServices:
//         final selection = addonSelections[addon.id];
//         return selection != null && selection['selectedServiceIds'] != null &&
//                (selection['selectedServiceIds'] as List).isNotEmpty;
//       default:
//         return tempSelectedAddons.any((a) => a.id == addon.id);
//     }
//   }
//
//   // Handle addon selection based on type
//   void handleAddonSelection(AddOnModel addon, {dynamic data}) {
//     setState(() {
//       final addonType = addon.addonType;
//       if (addonType == null) {
//         // Default to direct pricing for null addon types
//         if (tempSelectedAddons.any((a) => a.id == addon.id)) {
//           tempSelectedAddons.removeWhere((a) => a.id == addon.id);
//         } else {
//           tempSelectedAddons.add(addon);
//         }
//         return;
//       }
//
//       switch (addonType) {
//         case AddonType.direct:
//           if (tempSelectedAddons.any((a) => a.id == addon.id)) {
//             tempSelectedAddons.removeWhere((a) => a.id == addon.id);
//           } else {
//             tempSelectedAddons.add(addon);
//           }
//           break;
//         case AddonType.typeBased:
//           if (data != null && data['selectedOptionId'] != null) {
//             addonSelections[addon.id!] = data;
//             // Add to selected addons if not already there
//             if (!tempSelectedAddons.any((a) => a.id == addon.id)) {
//               tempSelectedAddons.add(addon);
//             }
//           }
//           break;
//         case AddonType.optionBased:
//           // Auto-selected, no action needed
//           break;
//         case AddonType.countBased:
//           if (data != null && data['count'] != null) {
//             addonSelections[addon.id!] = data;
//             if (data['count'] > 0) {
//               if (!tempSelectedAddons.any((a) => a.id == addon.id)) {
//                 tempSelectedAddons.add(addon);
//               }
//             } else {
//               tempSelectedAddons.removeWhere((a) => a.id == addon.id);
//             }
//           }
//           break;
//         case AddonType.multipleServices:
//           if (data != null && data['selectedServiceIds'] != null) {
//             addonSelections[addon.id!] = data;
//             if ((data['selectedServiceIds'] as List).isNotEmpty) {
//               if (!tempSelectedAddons.any((a) => a.id == addon.id)) {
//                 tempSelectedAddons.add(addon);
//               }
//             } else {
//               tempSelectedAddons.removeWhere((a) => a.id == addon.id);
//             }
//           }
//           break;
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _isLoadingNotifier.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final addOnsAsync = ref.watch(addOnsProvider(widget.service?.id ?? 0));
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Align(
//             alignment: Alignment.centerLeft,
//             child: Text(
//               widget.service?.name ?? "Electrical Service",
//               style: appTextTheme.titleMedium,
//             ),
//           ),
//           verticalSpaceMedium,
//           Flexible(
//             fit: FlexFit.loose,
//             child: SingleChildScrollView(
//               child: addOnsAsync.when(
//                 data: (addOns) {
//                   if (addOns.isEmpty) {
//                     return const Center(child: Text('No add-ons available'));
//                   }
//                   return Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFF2F2F2),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         if ((widget.service?.discountValue ?? 0) > 0)
//                           Text(
//                             "Prebook and save ${widget.service?.discountValue}%",
//                             style: appTextTheme.titleMedium,
//                           ),
//                         verticalSpaceSmall,
//                         if (kIsWeb)
//                           SingleChildScrollView(
//                             scrollDirection: Axis.horizontal,
//                             child: Row(
//                               children: addOns.asMap().entries.map((entry) {
//                                 final index = entry.key;
//                                 final addon = entry.value;
//                                 return Row(
//                                   children: [
//                                     IntrinsicWidth(
//                                       child: _buildAddonWidget(addon),
//                                     ),
//                                     if (index < addOns.length - 1) horizontalSpaceSmall,
//                                   ],
//                                 );
//                               }).toList(),
//                             ),
//                           )
//                         else
//                           ...addOns.map((addon) => _buildAddonWidget(addon)),
//                       ],
//                     ),
//                   );
//                 },
//                 loading: () => const Center(child: CircularProgressIndicator()),
//                 error: (error, stack) => Center(
//                   child: Text(
//                     "Error loading addons: ${error.toString()}",
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           verticalSpaceMedium,
//           SizedBox(
//             width: double.infinity,
//             child: ValueListenableBuilder<bool>(
//               valueListenable: _isLoadingNotifier,
//               builder: (context, isLoading, _) {
//                 return ElevatedButton(
//                   onPressed: isLoading ? null : _handleButtonAction,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.primary,
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: isLoading
//                       ? const SizedBox(
//                           height: 20,
//                           width: 20,
//                           child: CircularProgressIndicator(
//                             color: Colors.white,
//                             strokeWidth: 2.0,
//                           ),
//                         )
//                       : Text(
//                           widget.isYourTaskList == true ? "Confirm" : "Add task",
//                           style: appTextTheme.bodyMedium?.copyWith(
//                             color: Colors.white,
//                             fontSize: kIsWeb ? 24 : 18,
//                             fontWeight:
//                                 kIsWeb ? FontWeight.w400 : FontWeight.w500,
//                           ),
//                         ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAddonWidget(AddOnModel addon) {
//     final isSelected = isAddonSelected(addon);
//     final membershipType = addon.membershipType;
//     final buttonStyling = getButtonStylingByMembershipType(membershipType);
//
//     final addonType = addon.addonType;
//     if (addonType == null) {
//       // Default to direct pricing for null addon types
//       return _buildDirectAddonWidget(addon, isSelected, buttonStyling);
//     }
//
//     switch (addonType) {
//       case AddonType.direct:
//         return _buildDirectAddonWidget(addon, isSelected, buttonStyling);
//
//       case AddonType.typeBased:
//         return _buildTypeBasedAddonWidget(addon, isSelected, buttonStyling);
//
//       case AddonType.optionBased:
//         return _buildOptionBasedAddonWidget(addon, buttonStyling);
//
//       case AddonType.countBased:
//         return _buildCountBasedAddonWidget(addon, buttonStyling);
//
//       case AddonType.multipleServices:
//         return _buildMultipleServicesAddonWidget(addon, isSelected, buttonStyling);
//     }
//   }
//
//   Widget _buildDirectAddonWidget(AddOnModel addon, bool isSelected, Map<String, dynamic> buttonStyling) {
//     return AddOnsListTile(
//       addon: addon,
//       isSelected: isSelected,
//       tempSelectedAddons: tempSelectedAddons,
//       buttonColor: buttonStyling['buttonColor'],
//       buttonGradient: buttonStyling['buttonGradient'],
//       membershipType: addon.membershipType,
//       onTap: addon.preBookingFinalPrice?.toInt() == 0
//           ? null
//           : () => handleAddonSelection(addon),
//     );
//   }
//
//   Widget _buildTypeBasedAddonWidget(
//       AddOnModel addon, bool isSelected, Map<String, dynamic> buttonStyling) {
//     final buttonColor = buttonStyling['buttonColor'];
//     final buttonGradient = buttonStyling['buttonGradient'];
//     final selectedOptionId = addonSelections[addon.id]?['selectedOptionId'];
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         color: Colors.white,
//         border: Border.all(width: 1, color: const Color(0xffCACACA)),
//       ),
//       child: Column(
//         children: [
//
//           // Header with name and price
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         addon.name ?? "Type Based Addon",
//                         style: appTextTheme.titleSmall,
//                       ),
//                       verticalSpaceRegular,
//                       Row(
//                         children: [
//                           Text(
//                             "₹${addon.price?.toInt() ?? 0}",
//                             style: appTextTheme.headlineSmall?.copyWith(
//                               decoration: TextDecoration.lineThrough,
//                               color: AppColors.secondary,
//                               fontSize: 14,
//                             ),
//                           ),
//                           horizontalSpaceSmall,
//                           Text(
//                             "₹${addon.preBookingFinalPrice?.toInt() ?? 0}",
//                             style: appTextTheme.headlineSmall?.copyWith(
//                               color: AppColors.primary,
//                               fontSize: 14,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           // Options list (always show for type-based)
//           if (addon.pricingDetails != null) ...[
//             const Divider(height: 1),
//             ...addon.pricingDetails!
//                 .where((detail) => detail.optionName != null)
//                 .map((detail) {
//               final isOptionSelected = selectedOptionId == detail.optionName;
//               return GestureDetector(
//                 onTap: () {
//                   handleAddonSelection(addon,
//                       data: {'selectedOptionId': detail.optionName});
//                 },
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                   child: Row(
//                     children: [
//                       Flexible(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               detail.optionName ?? "Option",
//                               style: appTextTheme.bodySmall?.copyWith(color: AppColors.primary),
//                             ),
//                             verticalSpaceTiny,
//                             Text(
//                               "₹${detail.preBookingFinalPrice?.toInt() ?? 0}",
//                               style: appTextTheme.displaySmall?.copyWith(
//                                 color: AppColors.primary,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       // Custom Radio Button
//                       Container(
//                         width: 20,
//                         height: 20,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           border: Border.all(
//                             color: isOptionSelected ? AppColors.primary : Colors.grey[400]!,
//                             width: 2,
//                           ),
//                           color: Colors.white,
//                         ),
//                         child: isOptionSelected
//                             ? Container(
//                                 margin: const EdgeInsets.all(4),
//                                 decoration: const BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: AppColors.primary,
//                                 ),
//                               )
//                             : null,
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             }).toList(),
//           ],
//         ],
//       ),
//     );
//   }
//
//   Widget _buildOptionBasedAddonWidget(AddOnModel addon, Map<String, dynamic> buttonStyling) {
//     final buttonColor = buttonStyling['buttonColor'];
//     final buttonGradient = buttonStyling['buttonGradient'];
//     final selectedOptionId = addonSelections[addon.id]?['selectedOptionId'];
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         color: Colors.white,
//         border: Border.all(width: 1, color: const Color(0xffCACACA)),
//       ),
//       child: Column(
//         children: [
//           // Options list (always show for option-based)
//           if (addon.pricingDetails != null) ...[
//             ...addon.pricingDetails!
//                 .where((detail) =>
//                     detail.questionOptionId != null &&
//                     detail.questionOptionId == widget.optionId)
//                 .map((detail) {
//               return Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Row(
//                   children: [
//                     Flexible(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             addon.name ?? "Option Based Addon",
//                             style: appTextTheme.titleSmall,
//                           ),
//                           verticalSpaceTiny,
//                           Row(
//                             children: [
//                               Text(
//                                 "₹${detail.price?.toInt() ?? 0}",
//                                 style: appTextTheme.displaySmall?.copyWith(
//                                   decoration: TextDecoration.lineThrough,
//                                   color: AppColors.secondary,
//                                 ),
//                               ),
//                               horizontalSpaceTiny,
//                               Text(
//                                 "₹${detail.preBookingFinalPrice?.toInt() ?? 0}",
//                                 style: appTextTheme.displaySmall?.copyWith(
//                                   color: AppColors.primary,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 10, vertical: 16),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(10),
//                         color: buttonColor,
//                         gradient: buttonGradient,
//                       ),
//                       child: Text(
//                         "Selected",
//                         style: appTextTheme.headlineSmall?.copyWith(
//                           fontSize: 14,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }).toList(),
//           ],
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCountBasedAddonWidget(AddOnModel addon, Map<String, dynamic> buttonStyling) {
//     final currentCount = addonSelections[addon.id]?['count'] ?? 0;
//     final buttonColor = buttonStyling['buttonColor'];
//     final buttonGradient = buttonStyling['buttonGradient'];
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         color: Colors.white,
//         border: Border.all(width: 1, color: const Color(0xffCACACA)),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Row(
//           children: [
//             // Name and unit label container
//             Flexible(
//               flex: 3,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     addon.name ?? "Count Based Addon",
//                     style: appTextTheme.titleSmall,
//                   ),
//                   if (addon.unitLabel != null) ...[
//                     verticalSpaceTiny,
//                     Text(
//                       "Per ${addon.unitLabel}",
//                       style: appTextTheme.displaySmall?.copyWith(
//                         color: AppColors.secondary,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//
//             // Price container
//             Flexible(
//               flex: 2,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Text(
//                         "₹${addon.price?.toInt() ?? 0}",
//                         style: appTextTheme.headlineSmall?.copyWith(
//                           decoration: TextDecoration.lineThrough,
//                           color: AppColors.secondary,
//                           fontSize: 14,
//                         ),
//                       ),
//                       horizontalSpaceSmall,
//                       Text(
//                         "₹${addon.preBookingFinalPrice?.toInt() ?? 0}",
//                         style: appTextTheme.headlineSmall?.copyWith(
//                           color: AppColors.primary,
//                           fontSize: 14,
//                         ),
//                       ),
//                     ],
//                   ),
//                   if (currentCount > 0) ...[
//                     verticalSpaceTiny,
//                     Text(
//                       "Total: ₹${(addon.preBookingFinalPrice ?? addon.price ?? 0.0) * currentCount}",
//                       style: appTextTheme.bodyMedium?.copyWith(
//                         color: AppColors.primary,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//
//             // Count controls container - Now in column
//             Flexible(
//               flex: 1,
//               child: Column(
//                 children: [
//                   // Plus button
//                   Container(
//                     decoration: BoxDecoration(
//                       color: AppColors.primary,
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: IconButton(
//                       onPressed: () => handleAddonSelection(addon, data: {'count': currentCount + 1}),
//                       icon: const Icon(
//                         Icons.add,
//                         color: Colors.white,
//                         size: 20,
//                       ),
//                       padding: const EdgeInsets.all(8),
//                       constraints: const BoxConstraints(
//                         minWidth: 36,
//                         minHeight: 36,
//                       ),
//                     ),
//                   ),
//
//                   verticalSpaceTiny,
//
//                   // Count display
//                   Container(
//                     width: 40,
//                     height: 36,
//                     decoration: BoxDecoration(
//                       border: Border.all(color: AppColors.primary),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Center(
//                       child: Text(
//                         currentCount.toString(),
//                         style: appTextTheme.bodyMedium?.copyWith(
//                           color: AppColors.primary,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//
//                   verticalSpaceTiny,
//
//                   // Minus button
//                   Container(
//                     decoration: BoxDecoration(
//                       color: currentCount > 0 ? AppColors.primary : Colors.grey[300],
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: IconButton(
//                       onPressed: currentCount > 0
//                           ? () => handleAddonSelection(addon, data: {'count': currentCount - 1})
//                           : null,
//                       icon: Icon(
//                         Icons.remove,
//                         color: currentCount > 0 ? Colors.white : Colors.grey[600],
//                         size: 20,
//                       ),
//                       padding: const EdgeInsets.all(8),
//                       constraints: const BoxConstraints(
//                         minWidth: 36,
//                         minHeight: 36,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMultipleServicesAddonWidget(
//       AddOnModel addon, bool isSelected, Map<String, dynamic> buttonStyling) {
//     final buttonColor = buttonStyling['buttonColor'];
//     final buttonGradient = buttonStyling['buttonGradient'];
//     final selectedServiceIds =
//         addonSelections[addon.id]?['selectedServiceIds'] ?? <int>[];
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         color: Colors.white,
//         border: Border.all(width: 1, color: const Color(0xffCACACA)),
//       ),
//       child: Column(
//         children: [
//           // Header with name only
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     addon.name ?? "Multiple Services Addon",
//                     style: appTextTheme.titleSmall,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           // Services list (always show for multiple services)
//           if (addon.pricingDetails != null) ...[
//             const Divider(height: 1),
//             ...addon.pricingDetails!.map((detail) {
//               final isServiceSelected =
//                   selectedServiceIds.contains(detail.serviceId);
//               return GestureDetector(
//                 onTap: () {
//                   List<int> newSelectedIds = List.from(selectedServiceIds);
//                   if (isServiceSelected) {
//                     if (detail.serviceId != null) {
//                       newSelectedIds.remove(detail.serviceId!);
//                     }
//                   } else {
//                     if (detail.serviceId != null) {
//                       newSelectedIds.add(detail.serviceId!);
//                     }
//                   }
//                   handleAddonSelection(addon,
//                       data: {'selectedServiceIds': newSelectedIds});
//                 },
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//                   child: Row(
//                     children: [
//                       Flexible(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               detail.serviceName ?? "Service",
//                               style: appTextTheme.bodySmall?.copyWith(color: AppColors.primary),
//                             ),
//                             verticalSpaceTiny,
//                             Text(
//                               "₹${detail.preBookingFinalPrice?.toInt() ?? 0}",
//                               style: appTextTheme.displaySmall?.copyWith(
//                                 color: AppColors.primary,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       // Custom Checkbox
//                       Container(
//                         width: 20,
//                         height: 20,
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(3),
//                           border: Border.all(
//                             color: isServiceSelected
//                                 ? AppColors.primary
//                                 : Colors.grey[400]!,
//                             width: 2,
//                           ),
//                           color: isServiceSelected
//                               ? AppColors.primary
//                               : Colors.white,
//                         ),
//                         child: isServiceSelected
//                             ? const Icon(
//                                 Icons.check,
//                                 size: 14,
//                                 color: Colors.white,
//                               )
//                             : null,
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             }).toList(),
//           ],
//         ],
//       ),
//     );
//   }
//
//   // Transform selected addons into the new format for API
//   List<Map<String, dynamic>> _transformSelectedAddons() {
//
//     List<Map<String, dynamic>> transformedAddons = [];
//
//     for (final addon in tempSelectedAddons) {
//
//       final addonType = addon.addonType;
//       final selection = addonSelections[addon.id];
//
//       Map<String, dynamic> addonData = {
//         "id": addon.id,
//       };
//
//       bool shouldSkipDefaultAdd = false;
//
//       switch (addonType) {
//         case AddonType.direct:
//           // For direct pricing, just send the addon id
//           break;
//
//         case AddonType.typeBased:
//           // For type-based, send the selected option_id
//           if (selection != null && selection['selectedOptionId'] != null) {
//             // Find the pricing detail with matching option_name
//             final selectedOptionName = selection['selectedOptionId'];
//             final pricingDetail = addon.pricingDetails?.firstWhere(
//               (detail) => detail.optionName == selectedOptionName,
//               orElse: () => PricingDetail(),
//             );
//             if (pricingDetail?.optionId != null) {
//               addonData["selected_type_id"] = pricingDetail!.optionId;
//             } else {
//             }
//           }
//           break;
//
//         case AddonType.optionBased:
//           // For option-based, send the question_option_id
//           if (addon.pricingDetails != null && addon.pricingDetails!.isNotEmpty) {
//             final pricingDetail = addon.pricingDetails!.firstWhere(
//               (detail) => detail.questionOptionId != null && detail.questionOptionId == widget.optionId,
//               orElse: () => PricingDetail(),
//             );
//             if (pricingDetail.questionOptionId != null) {
//               addonData["selected_type_id"] = pricingDetail.questionOptionId;
//             } else {
//             }
//           }
//           break;
//
//         case AddonType.countBased:
//           // For count-based, send the count
//           if (selection != null && selection['count'] != null) {
//             addonData["count"] = selection['count'];
//           }
//           break;
//
//         case AddonType.multipleServices:
//           // For multiple services, create separate entries for each selected service
//           if (selection != null && selection['selectedServiceIds'] != null) {
//             final selectedServiceIds = selection['selectedServiceIds'] as List<int>;
//             if (selectedServiceIds.isNotEmpty) {
//               // Create separate entry for each selected service
//               for (final serviceId in selectedServiceIds) {
//                 final multipleServiceData = {
//                   "id": addon.id,
//                   "selected_type_id": serviceId,
//                 };
//                 transformedAddons.add(multipleServiceData);
//               }
//               // Skip the default addonData.add() since we're adding entries directly
//               shouldSkipDefaultAdd = true;
//             }
//           }
//           break;
//
//         default:
//           // For unknown types, just send the addon id
//           break;
//       }
//
//       if (!shouldSkipDefaultAdd) {
//         transformedAddons.add(addonData);
//       }
//     }
//
//     return transformedAddons;
//   }
//
//   // Show dialog when trying to add service from different category
//   Future<bool> _showCategoryConflictDialog() async {
//     final cartNotifier = ref.read(cartProvider.notifier);
//     final currentCategoryName = cartNotifier.getCartCategoryName();
//     final newCategoryName = cartNotifier.getCategoryNameById(widget.categoryId);
//
//     return await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           title: Text(
//             'Replace Cart Items',
//             style: appTextTheme.titleMedium?.copyWith(
//               color: AppColors.primary,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Your cart contains services from',
//                 style: appTextTheme.bodyMedium?.copyWith(
//                   color: AppColors.secondary,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 '"$currentCategoryName"',
//                 style: appTextTheme.bodyMedium?.copyWith(
//                   color: AppColors.primary,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'Do you want to discard the current selection and add services from',
//                 style: appTextTheme.bodyMedium?.copyWith(
//                   color: AppColors.secondary,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 '"$newCategoryName"?',
//                 style: appTextTheme.bodyMedium?.copyWith(
//                   color: AppColors.primary,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(false),
//               child: Text(
//                 'Cancel',
//                 style: appTextTheme.bodyMedium?.copyWith(
//                   color: AppColors.secondary,
//                 ),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () => Navigator.of(context).pop(true),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primary,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//               child: Text(
//                 'Replace',
//                 style: appTextTheme.bodyMedium?.copyWith(
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     ) ?? false;
//   }
//
//   // Handle button action for both confirm and add task modes
//   Future<void> _handleButtonAction() async {
//     _isLoadingNotifier.value = true;
//     try {
//       if (widget.isYourTaskList) {
//         // For YourTaskList mode, return both addons and selections
//         _isLoadingNotifier.value = false;
//         final result = {
//           'addons': tempSelectedAddons,
//           'addonSelections': addonSelections,
//         };
//         Navigator.pop(context, result);
//       } else {
//         // Create cart item
//         final cartItem = CartItem(
//           service: widget.service!,
//           questionOptionId: widget.optionId,
//           addons: tempSelectedAddons,
//           addonSelections: addonSelections, // Pass the addon selections
//           packageId: widget.packageId,
//           packageBookingId: widget.packageBookingId,
//           isPackageServiceBooking: widget.isPackageServiceBooking,
//           categoryId: widget.categoryId,
//         );
//
//         // Check for category conflict
//         final cartNotifier = ref.read(cartProvider.notifier);
//
//         if (cartNotifier.hasDifferentCategory(widget.categoryId)) {
//           // Show dialog for category conflict
//           final shouldReplace = await _showCategoryConflictDialog();
//
//           if (!shouldReplace) {
//             // User cancelled, don't add to cart
//             _isLoadingNotifier.value = false;
//             return;
//           }
//
//           // User chose to replace, clear cart and add new item
//           cartNotifier.replaceCartWithItem(cartItem);
//         } else {
//           // No conflict, add to cart normally
//           cartNotifier.addToCart(cartItem);
//         }
//
//         // Show success message and close modal
//         _isLoadingNotifier.value = false;
//
//         if (!mounted) return;
//         // Close the modal
//         Navigator.pop(context);
//
//         // Automatically navigate to cart
//         ref.read(taskServiceProvider).navigateToCart(context);
//       }
//     } catch (e) {
//       _isLoadingNotifier.value = false;
//       if (widget.isYourTaskList) {
//         final result = {
//           'addons': tempSelectedAddons,
//           'addonSelections': addonSelections,
//         };
//         Navigator.pop(context, result);
//       }
//     }
//   }
// }
//
// //           showModalBottomSheet(
// //                           context: context,
// //                           isScrollControlled: true,
// //                           backgroundColor: Colors.transparent,
// //                           builder: (context) => AddNoteModelSheet(),
// //                         );
//
// class AddOnsListTile extends StatelessWidget {
//   const AddOnsListTile(
//       {super.key,
//       required this.addon,
//       required this.isSelected,
//       required this.tempSelectedAddons,
//       this.buttonColor,
//       this.buttonGradient,
//       required this.membershipType,
//       required this.onTap});
//   final AddOnModel addon;
//   final bool isSelected;
//   final List<AddOnModel> tempSelectedAddons;
//   final Color? buttonColor;
//   final Gradient? buttonGradient;
//   final MembershipType? membershipType;
//   final void Function()? onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final tooltipController = SuperTooltipController();
//
//     return Padding(
//       padding: const EdgeInsets.only(right: kIsWeb ? 16 : 0),
//       child: Column(
//         children: [
//           Container(
//             decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(10),
//                 color: Colors.white,
//                 border: Border.all(width: 1, color: const Color(0xffCACACA))),
//             child: Padding(
//               padding:
//                   const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Text(
//                             addon.name ?? "Spares Procurement",
//                             style: appTextTheme.titleSmall,
//                           ),
//                           horizontalSpaceTiny,
//                           GestureDetector(
//                             onTap: () async {
//                               await tooltipController.showTooltip();
//                             },
//                             child: SuperTooltip(
//                               controller: tooltipController,
//                               showBarrier: true,
//                               barrierColor: Colors.transparent,
//                               backgroundColor: const Color(0xFFEBEBEB),
//                               popupDirection: TooltipDirection.down,
//                               arrowLength: 20,
//                               arrowBaseWidth: 40,
//                               borderColor: const Color(0xFFEBEBEB),
//                               arrowTipDistance: 15,
//                               borderRadius: 10,
//                               hasShadow: false,
//                               shadowColor: const Color(0xFFEBEBEB),
//                               shadowBlurRadius: 10,
//                               content: Container(
//                                 width: 300,
//                                 child: Text(
//                                   addon.name?.toLowerCase().contains('spares procurement') == true
//                                       ? "To save you the trouble, our Taskman will fetch the required spare parts for you from any nearby store (30 Mins) 🛠️✨ A small convenience fee applies for the same. Please note: The cost of the spare is not included in the booking fee. You'll receive the original purchase bill from the store."
//                                       : "Some tasks, like working at heights or moving heavy materials, require an extra pair of hands 🧑‍🔧👷‍♂️! For these bigger jobs, an additional helper will accompany our Lead Taskman to ensure things get done faster and more efficiently.",
//                                   style: const TextStyle(
//                                     fontSize: 16,
//                                     height: 1.5,
//                                     color: Color(0xFF6A6A6A),
//                                     fontWeight: FontWeight.w400,
//                                   ),
//                                 ),
//                               ),
//                               child: const Icon(
//                                 Icons.info_outline,
//                                 color: AppColors.secondary,
//                                 size: 16,
//                               ),
//                             ),
//                           )
//                         ],
//                       ),
//                       verticalSpaceRegular,
//                       Row(
//                         children: [
//                           Text(
//                             "₹${addon.price?.toInt() ?? 0}",
//                             style: appTextTheme.headlineSmall?.copyWith(
//                               decoration: TextDecoration.lineThrough,
//                               color: AppColors.secondary,
//                               fontSize: kIsWeb ? 16 : 14,
//                             ),
//                           ),
//                           horizontalSpaceSmall,
//                           Text(
//                             "₹${addon.preBookingFinalPrice?.toInt() ?? 0}",
//                             style: appTextTheme.headlineSmall?.copyWith(
//                               color: AppColors.primary,
//                               fontSize: kIsWeb ? 16 : 14,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   horizontalSpaceSemiLarge,
//                   InkWell(
//                       onTap: onTap,
//                       child: Container(
//                         padding: EdgeInsets.symmetric(
//                             horizontal: isSelected ||
//                                     addon.preBookingFinalPrice?.toInt() == 0
//                                 ? 10
//                                 : 16,
//                             vertical: 16),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(10),
//                           color: buttonColor,
//                           gradient: buttonGradient,
//                         ),
//                         child: Text(
//                           addon.preBookingFinalPrice?.toInt() == 0
//                               ? "Free for you!"
//                               : isSelected
//                                   ? "Selected"
//                                   : "Add to list",
//                           style: appTextTheme.headlineSmall?.copyWith(
//                             fontSize: kIsWeb ? 16 : 14,
//                             color: membershipType == MembershipType.general &&
//                                         isSelected ||
//                                     addon.preBookingFinalPrice?.toInt() == 0
//                                 ? AppColors.primary
//                                 : Colors.white,
//                           ),
//                         ),
//                       )),
//                 ],
//               ),
//             ),
//           ),
//           verticalSpaceSmall,
//         ],
//       ),
//     );
//   }
// }

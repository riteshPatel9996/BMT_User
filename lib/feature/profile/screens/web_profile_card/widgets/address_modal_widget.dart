import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/app_utiles.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/google_map.dart';

class AddressModalWidget extends ConsumerWidget {
  final String title;
  final Function(Map<String, dynamic> addressData)? onConfirm;
  final Function()? onDelete;

  const AddressModalWidget({
    required this.title,
    this.onConfirm,
    this.onDelete,
    Key? key,
  }) : super(key: key);

  static void show(BuildContext context, {
    required String title,
    Function(Map<String, dynamic> addressData)? onConfirm,
    Function()? onDelete,
  }) {
    AppUtils.showCustomDialog(
      context: context,
      maxHeight: 700,
      child: AddressModalWidget(
        title: title,
        onConfirm: onConfirm,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextEditingController searchController = TextEditingController();
    final TextEditingController addressController = TextEditingController();
    final TextEditingController directionsController = TextEditingController();
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: appTextTheme.titleMedium),
        verticalSpaceRegular,
        // Search Bar
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText:
                  'Soona Mahal, 143, Marine Dr, Churchgate, Mumbai, Maharashtra 400020',
              hintStyle: appTextTheme.labelMedium?.copyWith(
                color: AppColors.secondary,
              ),
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: const Icon(Icons.edit, color: Colors.grey),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
        verticalSpaceRegular,
        // Use current location
        InkWell(
          onTap: () {},
          child: Text('Use my current location', style: appTextTheme.titleSmall),
        ),
        verticalSpaceRegular,
        // Map
        const SizedBox(
          height: 200,
          child: GoogleMapPickerWidget(
            showLocationButton: true,
            showMapTypeButton: false,
          ),
        ),
        verticalSpaceRegular,
        // Saved addresses
        Row(
          children: [
            Expanded(
              child:  TextFormField(
                decoration:  InputDecoration(
                  hintStyle: appTextTheme.labelMedium?.copyWith(color: AppColors.secondary),
                  hintText: 'Building name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter building name';
                  }
                  return null;
                },
              ),
            ),
            horizontalSpaceRegular,
            Expanded(
              child:  TextFormField(
                decoration:  InputDecoration(
                  hintStyle: appTextTheme.labelMedium?.copyWith(color: AppColors.secondary),
                  hintText: 'Save as',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter building name';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        verticalSpaceRegular,
        // Address input
        TextField(
          controller: addressController,
          decoration: InputDecoration(
            hintStyle: appTextTheme.labelMedium?.copyWith(color: AppColors.secondary),
            hintText: 'House / Flat / Floor number',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        verticalSpaceRegular,
        // Optional directions
        TextField(
          controller: directionsController,
          decoration: InputDecoration(
            hintStyle: appTextTheme.labelMedium?.copyWith(color: AppColors.secondary),
            hintText: 'Directions to reach (optional)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        verticalSpaceRegular,
        // Action buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  if (onDelete != null) {
                    onDelete!();
                  }
                  Navigator.pop(context);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Delete',
                  style: appTextTheme.displayMedium?.copyWith(color: const Color(0xffD70015)),
                ),
              ),
            ),
            horizontalSpaceRegular,
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  if (onConfirm != null) {
                    final addressData = {
                      'address': addressController.text,
                      'directions': directionsController.text,
                      'searchQuery': searchController.text,
                    };
                    onConfirm!(addressData);
                  }
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Confirm',
                  style: appTextTheme.displayMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              )
            ),
          ],
        ),
      ],
    );
  }
} 
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/LabeledWidget.dart';

class AddressFormWidget extends StatelessWidget {
  final String title;
  final TextEditingController addressController;
  final TextEditingController street2Controller;
  final TextEditingController zipController;
  final TextEditingController countryController;
  final VoidCallback? onChanged;

  const AddressFormWidget({
    Key? key,
    required this.title,
    required this.addressController,
    required this.street2Controller,
    required this.zipController,
    required this.countryController,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: appTextTheme.titleSmall?.copyWith(
            color: const Color(0xff6A6A6A),
          ),
        ),
        verticalSpaceSmall,
        kIsWeb
            ? Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: LabeledWidget(
                          label: "Address",
                          child: TextFormField(
                            style: appTextTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                                fontSize: isMobile ? 16 : 18),
                            controller: addressController,
                            onChanged: (_) => onChanged?.call(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter address';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      isMobile
                          ? horizontalSpaceSmall
                          : horizontalSpaceRegular,
                      Expanded(
                        child: LabeledWidget(
                          label: "Street 2",
                          child: TextField(
                            style: appTextTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                                fontSize: isMobile ? 16 : 18),
                            controller: street2Controller,
                            onChanged: (_) => onChanged?.call(),
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  isMobile ? verticalSpaceSmall : verticalSpaceMedium,
                  Row(
                    children: [
                      Expanded(
                        child: LabeledWidget(
                          label: "City",
                          child: TextFormField(
                            initialValue: "Mumbai",
                            readOnly: true,
                            style: appTextTheme.labelMedium?.copyWith(
                                color: Colors.grey[600],
                                fontSize: isMobile ? 16 : 18),
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      isMobile
                          ? horizontalSpaceSmall
                          : horizontalSpaceRegular,
                      Expanded(
                        child: LabeledWidget(
                          label: "State",
                          child: TextFormField(
                            initialValue: "MH",
                            readOnly: true,
                            style: appTextTheme.labelMedium?.copyWith(
                                color: Colors.grey[600],
                                fontSize: isMobile ? 16 : 18),
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  isMobile ? verticalSpaceSmall : verticalSpaceMedium,
                  Row(
                    children: [
                      Expanded(
                        child: LabeledWidget(
                          label: "ZIP Code",
                          child: TextFormField(
                            style: appTextTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                                fontSize: isMobile ? 16 : 18),
                            controller: zipController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => onChanged?.call(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter ZIP code';
                              }
                              if (!RegExp(r'^\d+$').hasMatch(value.trim())) {
                                return 'Please enter valid ZIP code';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      isMobile
                          ? horizontalSpaceSmall
                          : horizontalSpaceRegular,
                      Expanded(
                        child: LabeledWidget(
                          label: "Country",
                          child: TextFormField(
                            style: appTextTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                                fontSize: isMobile ? 16 : 18),
                            controller: countryController,
                            onChanged: (_) => onChanged?.call(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter country';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(8)),
                                borderSide: BorderSide(
                                    color: Color(0xffCACACA)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  isMobile ? verticalSpaceSmall : verticalSpaceMedium,
                  LabeledWidget(
                    label: "State Code",
                    child: TextFormField(
                      initialValue: "27",
                      readOnly: true,
                      style: appTextTheme.labelMedium?.copyWith(
                          color: Colors.grey[600],
                          fontSize: isMobile ? 16 : 18),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(
                              Radius.circular(8)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(
                              Radius.circular(8)),
                          borderSide: BorderSide(
                              color: Color(0xffCACACA)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(
                              Radius.circular(8)),
                          borderSide: BorderSide(
                              color: Color(0xffCACACA)),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  LabeledWidget(
                    label: "Address",
                    child: TextFormField(
                      style: appTextTheme.labelMedium?.copyWith(
                          color: AppColors.secondary,
                          fontSize: isMobile ? 16 : 18),
                      controller: addressController,
                      onChanged: (_) => onChanged?.call(),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter address';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                          borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                          borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                        ),
                      ),
                    ),
                  ),
                  verticalSpaceRegular,
                  LabeledWidget(
                    label: "Street 2",
                    child: TextField(
                      style: appTextTheme.labelMedium?.copyWith(
                          color: AppColors.secondary,
                          fontSize: isMobile ? 16 : 18),
                      controller: street2Controller,
                      onChanged: (_) => onChanged?.call(),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                          borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                          borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                        ),
                      ),
                    ),
                  ),
                  verticalSpaceRegular,
                  Row(
                    children: [
                      Expanded(
                        child: LabeledWidget(
                          label: "City",
                          child: TextFormField(
                            initialValue: "Mumbai",
                            readOnly: true,
                            style: appTextTheme.labelMedium?.copyWith(
                                color: Colors.grey[600],
                                fontSize: isMobile ? 16 : 18),
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                                borderSide:
                                    BorderSide(color: Color(0xffCACACA)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                                borderSide:
                                    BorderSide(color: Color(0xffCACACA)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      horizontalSpaceSmall,
                      Expanded(
                        child: LabeledWidget(
                          label: "State",
                          child: TextFormField(
                            initialValue: "MH",
                            readOnly: true,
                            style: appTextTheme.labelMedium?.copyWith(
                                color: Colors.grey[600],
                                fontSize: isMobile ? 16 : 18),
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                                borderSide:
                                    BorderSide(color: Color(0xffCACACA)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                                borderSide:
                                    BorderSide(color: Color(0xffCACACA)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceRegular,
                  Row(
                    children: [
                      Expanded(
                                child: LabeledWidget(
                                  label: "ZIP Code",
                                  child: TextFormField(
                                    style: appTextTheme.labelMedium?.copyWith(
                                        color: AppColors.secondary,
                                        fontSize: isMobile ? 16 : 18),
                                    controller: zipController,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) => onChanged?.call(),
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Please enter ZIP code';
                                      }
                                      if (!RegExp(r'^\d+$').hasMatch(value.trim())) {
                                        return 'Please enter valid ZIP code';
                                      }
                                      return null;
                                    },
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.all(Radius.circular(8)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.all(Radius.circular(8)),
                                        borderSide:
                                            BorderSide(color: Color(0xffCACACA)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.all(Radius.circular(8)),
                                        borderSide:
                                            BorderSide(color: Color(0xffCACACA)),
                                      ),
                                    ),
                                  ),
                                ),
                      ),
                      horizontalSpaceSmall,
                      Expanded(
                        child: LabeledWidget(
                          label: "Country",
                          child: TextFormField(
                            style: appTextTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                                fontSize: isMobile ? 16 : 18),
                            controller: countryController,
                            onChanged: (_) => onChanged?.call(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter country';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                                borderSide:
                                    BorderSide(color: Color(0xffCACACA)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                                borderSide:
                                    BorderSide(color: Color(0xffCACACA)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceRegular,
                  LabeledWidget(
                    label: "State Code",
                    child: TextFormField(
                      initialValue: "27",
                      readOnly: true,
                      style: appTextTheme.labelMedium?.copyWith(
                          color: Colors.grey[600],
                          fontSize: isMobile ? 16 : 18),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                          borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                          borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ],
    );
  }
}

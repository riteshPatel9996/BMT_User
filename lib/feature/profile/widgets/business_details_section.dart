import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/LabeledWidget.dart';
import '../../../core/widgets/symmetric_padding.dart';

class BusinessDetailsSection extends StatefulWidget {
  final TextEditingController businessNameController;
  final TextEditingController businessPhoneController;
  final TextEditingController gstNumberController;
  final TextEditingController msmeNumberController;

  const BusinessDetailsSection({
    Key? key,
    required this.businessNameController,
    required this.businessPhoneController,
    required this.gstNumberController,
    required this.msmeNumberController,
  }) : super(key: key);

  @override
  State<BusinessDetailsSection> createState() => _BusinessDetailsSectionState();
}

class _BusinessDetailsSectionState extends State<BusinessDetailsSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: const Color(0xffF2F2F2),
      ),
      child: SymmetricPadding(
        vertical: 24,
        horizontal: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Add business details to receive a\nGST invoice",
                    style: appTextTheme.titleSmall?.copyWith(
                      color: const Color(0xff6A6A6A),
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.remove_circle_outline_rounded
                        : Icons.add_circle_outline_rounded,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
            verticalSpaceSmall,
            if (_isExpanded) ...[
              RichText(
                text: TextSpan(
                  text:
                  "Add your business details to receive a GST invoice for all your bookings. Not just that! Avail exclusive discounts by simply providing us with your MSME number. Know more ",
                  style: appTextTheme.headlineSmall?.copyWith(
                    color: const Color(0xff6A6A6A),
                  ),
                  children: [
                    TextSpan(
                      text: "here",
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          print("Redirect to GST details page");
                        },
                    ),
                  ],
                ),
              ),
              verticalSpaceMedium,
              LabeledWidget(
                label: "Business name",
                child: TextField(
                  controller: widget.businessNameController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              verticalSpaceRegular,
              LabeledWidget(
                label: "Business contact number",
                child: TextField(
                  controller: widget.businessPhoneController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              verticalSpaceRegular,
              LabeledWidget(
                label: "GST number",
                child: TextField(
                  controller: widget.gstNumberController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              verticalSpaceRegular,
              LabeledWidget(
                label: "MSME Number",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: "MSME Number ",
                        style: appTextTheme.displaySmall?.copyWith(
                          color: const Color(0xff6A6A6A),
                        ),
                        children: [
                          TextSpan(
                            text: "(Avail exclusive discounts for your MSME)",
                            style: appTextTheme.displaySmall?.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    verticalSpaceSmall,
                    TextField(
                      controller: widget.msmeNumberController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

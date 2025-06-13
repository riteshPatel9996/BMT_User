import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:super_tooltip/super_tooltip.dart';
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
  final _tooltipController = SuperTooltipController();

  Future<bool> _willPopCallback() async {
    if (_tooltipController.isVisible) {
      await _tooltipController.hideTooltip();
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    _tooltipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return WillPopScope(
      onWillPop: _willPopCallback,
      child: Container(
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
                  children: [
                    Expanded(
                      child: Text(
                        "Add business details to receive a GST invoice",
                        style: appTextTheme.titleSmall?.copyWith(
                          color: const Color(0xff6A6A6A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    kIsWeb
                        ? GestureDetector(
                            onTap: () async {
                              await _tooltipController.showTooltip();
                            },
                            child: SuperTooltip(
                              controller: _tooltipController,
                              showBarrier: true,
                              barrierColor: Colors.transparent,
                              backgroundColor: const Color(0xFFEBEBEB),
                              popupDirection: TooltipDirection.down,
                              arrowLength: 20,
                              arrowBaseWidth: 40,
                              borderColor: Color(0xFFEBEBEB),
                              arrowTipDistance: 15,
                              borderRadius: 10,
                              hasShadow: false,
                              shadowColor: Color(0xFFEBEBEB),
                              shadowBlurRadius: 10,
                              content: Container(
                                width: 300,
                                child: RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontSize: 16,
                                      height: 1.5,
                                      color: Color(0xFF6A6A6A),
                                      fontWeight: FontWeight.w400,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text:
                                            "Add your business details to receive a GST invoice for all your bookings. Not just that! Avail exclusive discounts by simply providing us with your MSME number. Know more ",
                                      ),
                                      TextSpan(
                                        text: "here",
                                        style: const TextStyle(
                                          color: Color(0xFF61007D),
                                          decoration: TextDecoration.underline,
                                          decorationColor: Color(0xFF61007D),
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () async {
                                            print("Know more clicked");
                                            await _tooltipController
                                                .hideTooltip();
                                          },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              child: const Icon(
                                Icons.info_outline_rounded,
                                color: Color(0xff6A6A6A),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),

                    Icon(
                      _isExpanded
                          ? Icons.remove_circle_outline_rounded
                          : Icons.add_circle_outline_rounded,
                      size: isMobile ? 24 : 32,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
              verticalSpaceSmall,
              if (_isExpanded) ...[
                kIsWeb
                    ? const SizedBox.shrink()
                    : RichText(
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
                kIsWeb
                    ? Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: LabeledWidget(
                                  label: "Business name",
                                  child: TextField(
                                    style: appTextTheme.labelMedium?.copyWith(
                                        color: AppColors.secondary,
                                        fontSize: isMobile ? 16 : 18),
                                    controller: widget.businessNameController,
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
                                    // decoration: const InputDecoration(
                                    //   border: OutlineInputBorder(
                                    //     borderRadius: BorderRadius.all(
                                    //         Radius.circular(8)),
                                    //   ),
                                    //   contentPadding: EdgeInsets.symmetric(
                                    //       horizontal: 16, vertical: 12),
                                    // ),
                                  ),
                                ),
                              ),
                              isMobile
                                  ? horizontalSpaceSmall
                                  : horizontalSpaceRegular,
                              Expanded(
                                child: LabeledWidget(
                                  label: "Business contact number",
                                  child: TextField(
                                    style: appTextTheme.labelMedium?.copyWith(
                                        color: AppColors.secondary,
                                        fontSize: isMobile ? 16 : 18),
                                    controller: widget.businessPhoneController,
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
                                  label: "GST number",
                                  child: TextField(
                                    style: appTextTheme.labelMedium?.copyWith(
                                        color: AppColors.secondary,
                                        fontSize: isMobile ? 16 : 18),
                                    controller: widget.gstNumberController,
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
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        text: "MSME Number ",
                                        style:
                                            appTextTheme.displaySmall?.copyWith(
                                          color: const Color(0xff6A6A6A),
                                        ),
                                        children: [
                                          TextSpan(
                                            text:
                                                "(Avail exclusive discounts for your MSME)",
                                            style: appTextTheme.displaySmall
                                                ?.copyWith(
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    verticalSpaceSmall,
                                    TextField(
                                      style: appTextTheme.labelMedium?.copyWith(
                                          color: AppColors.secondary,
                                          fontSize: isMobile ? 16 : 18),
                                      controller: widget.msmeNumberController,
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
                                  ],
                                ),
                              )
                            ],
                          )
                        ],
                      )
                    : Column(
                        children: [
                          LabeledWidget(
                            label: "Business name",
                            child: TextField(
                              style: appTextTheme.labelMedium?.copyWith(
                                  color: AppColors.secondary,
                                  fontSize: isMobile ? 16 : 18),
                              controller: widget.businessNameController,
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
                            label: "Business contact number",
                            child: TextField(
                              style: appTextTheme.labelMedium?.copyWith(
                                  color: AppColors.secondary,
                                  fontSize: isMobile ? 16 : 18),
                              controller: widget.businessPhoneController,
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
                            label: "GST number",
                            child: TextField(
                              style: appTextTheme.labelMedium?.copyWith(
                                  color: AppColors.secondary,
                                  fontSize: isMobile ? 16 : 18),
                              controller: widget.gstNumberController,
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
                          Column(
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
                                      text:
                                          "(Avail exclusive discounts for your MSME)",
                                      style:
                                          appTextTheme.displaySmall?.copyWith(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              verticalSpaceSmall,
                              TextField(
                                style: appTextTheme.labelMedium?.copyWith(
                                    color: AppColors.secondary,
                                    fontSize: isMobile ? 16 : 18),
                                controller: widget.msmeNumberController,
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
                            ],
                          )
                        ],
                      )
              ],
            ],
          ),
        ),
      ),
    );
  }
}
